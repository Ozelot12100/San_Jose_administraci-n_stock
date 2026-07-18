-- =====================================================================
-- 0003_rpc.sql — Operaciones de stock atómicas.
--
-- Arquitectura de dos capas (cambio clave respecto a v1):
--
--   * interno_registrar_movimiento / interno_ajustar_stock: el CORAZÓN
--     transaccional. Mantienen la invariante stock<->ledger (bloqueo
--     FOR UPDATE, stock nunca negativo, cada cambio deja movimiento) y
--     aceptan p_fecha_utc para backdating. SOLO ejecutables por el owner:
--     los usa el seed (historial demo) y las RPC públicas. Así la
--     invariante vive en UN solo lugar en vez de duplicada a mano.
--
--   * registrar_movimiento / ajustar_stock: la SUPERFICIE pública. Hacen
--     la autorización (identidad, rol, área, insumo activo) y delegan;
--     fuerzan fecha_utc = now() — ningún cliente puede backdatear.
--
-- La trazabilidad de correcciones es estructural: ajustar_stock acepta
-- p_movimiento_original y lo persiste en id_movimiento_ajustado (v1 lo
-- anexaba como texto "[ajuste X -> Y]" en observaciones, lo que además
-- reventaba el CHECK de 300 caracteres).
-- =====================================================================

-- ---------------------------------------------------------------------
-- interno_registrar_movimiento: entradas y salidas, sin autorización.
-- Confía en su llamante (owner); valida el DOMINIO: tipos, cantidades,
-- coherencia de tenant y la invariante de stock.
-- ---------------------------------------------------------------------
create or replace function public.interno_registrar_movimiento(
    p_usuario       uuid,
    p_insumo        uuid,
    p_tipo          public.tipo_movimiento,
    p_cantidad      integer,
    p_area          uuid,
    p_observaciones text default null,
    p_fecha_utc     timestamptz default now()
)
returns public.movimientos
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    v_tenant uuid;
    v_stock  integer;
    v_nuevo  integer;
    v_mov    public.movimientos;
begin
    if p_tipo not in ('entrada', 'salida') then
        raise exception 'tipo_invalido: use ajustar_stock para ajustes' using errcode = 'P0001';
    end if;
    if p_cantidad is null or p_cantidad <= 0 then
        raise exception 'cantidad_invalida: debe ser mayor a cero' using errcode = 'P0001';
    end if;

    -- Bloqueo de la fila del insumo (serializa movimientos concurrentes).
    select id_tenant, stock into v_tenant, v_stock
      from public.insumos
     where id = p_insumo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    -- Coherencia de tenant: usuario y área deben ser del tenant del insumo.
    if not exists (
        select 1 from public.perfiles
        where id = p_usuario and id_tenant = v_tenant
    ) then
        raise exception 'usuario_invalido: no pertenece al tenant del insumo' using errcode = 'P0001';
    end if;
    if not exists (
        select 1 from public.areas
        where id = p_area and id_tenant = v_tenant
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    if p_tipo = 'entrada' then
        v_nuevo := v_stock + p_cantidad;
    else -- salida
        if v_stock < p_cantidad then
            raise exception 'stock_insuficiente: hay % y se piden %', v_stock, p_cantidad using errcode = 'P0001';
        end if;
        v_nuevo := v_stock - p_cantidad;
    end if;

    insert into public.movimientos
        (id_tenant, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
    values
        (v_tenant, p_tipo, p_cantidad, coalesce(p_fecha_utc, now()),
         p_insumo, p_usuario, p_area, p_observaciones)
    returning * into v_mov;

    update public.insumos set stock = v_nuevo where id = p_insumo;

    return v_mov;
end;
$$;

-- ---------------------------------------------------------------------
-- interno_ajustar_stock: fija stock absoluto (conteo físico), registra
-- 'ajuste' con |delta| y, si se indica, referencia al movimiento original.
-- ---------------------------------------------------------------------
create or replace function public.interno_ajustar_stock(
    p_usuario             uuid,
    p_insumo              uuid,
    p_area                uuid,
    p_nuevo_stock         integer,
    p_observaciones       text default null,
    p_fecha_utc           timestamptz default now(),
    p_movimiento_original uuid default null
)
returns public.movimientos
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    v_tenant uuid;
    v_stock  integer;
    v_delta  integer;
    v_mov    public.movimientos;
begin
    if p_nuevo_stock is null or p_nuevo_stock < 0 then
        raise exception 'stock_invalido: no puede ser negativo' using errcode = 'P0001';
    end if;

    select id_tenant, stock into v_tenant, v_stock
      from public.insumos
     where id = p_insumo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    if not exists (
        select 1 from public.perfiles
        where id = p_usuario and id_tenant = v_tenant
    ) then
        raise exception 'usuario_invalido: no pertenece al tenant del insumo' using errcode = 'P0001';
    end if;
    if not exists (
        select 1 from public.areas
        where id = p_area and id_tenant = v_tenant
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    -- El movimiento corregido debe ser del mismo tenant e insumo.
    if p_movimiento_original is not null and not exists (
        select 1 from public.movimientos
        where id = p_movimiento_original
          and id_tenant = v_tenant
          and id_insumo = p_insumo
    ) then
        raise exception 'movimiento_original_invalido' using errcode = 'P0001';
    end if;

    v_delta := p_nuevo_stock - v_stock;
    if v_delta = 0 then
        raise exception 'sin_cambio: el stock ya es %', p_nuevo_stock using errcode = 'P0001';
    end if;

    insert into public.movimientos
        (id_tenant, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area,
         id_movimiento_ajustado, observaciones)
    values
        (v_tenant, 'ajuste', abs(v_delta), coalesce(p_fecha_utc, now()),
         p_insumo, p_usuario, p_area, p_movimiento_original, p_observaciones)
    returning * into v_mov;

    update public.insumos set stock = p_nuevo_stock where id = p_insumo;

    return v_mov;
end;
$$;

-- ---------------------------------------------------------------------
-- registrar_movimiento (PÚBLICA): autorización + delegación.
--   entrada -> stock += cantidad
--   salida  -> stock -= cantidad (falla si no alcanza)
-- Empleado: solo en su propia área. Administrador: cualquier área del tenant.
-- ---------------------------------------------------------------------
create or replace function public.registrar_movimiento(
    p_insumo        uuid,
    p_tipo          public.tipo_movimiento,
    p_cantidad      integer,
    p_area          uuid,
    p_observaciones text default null
)
returns public.movimientos
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    v_tenant  uuid;
    v_rol     public.rol_usuario;
    v_mi_area uuid;
    v_activo  boolean;
begin
    -- Identidad del llamante (SECURITY DEFINER salta RLS: validamos a mano).
    select id_tenant, rol, id_area, activo
      into v_tenant, v_rol, v_mi_area, v_activo
      from public.perfiles where id = auth.uid();
    if v_tenant is null then
        raise exception 'sin_perfil: usuario sin perfil asociado' using errcode = 'P0001';
    end if;
    if not v_activo then
        raise exception 'usuario_inactivo' using errcode = 'P0001';
    end if;

    -- El área destino debe existir, ser del tenant y estar activa.
    if not exists (
        select 1 from public.areas
        where id = p_area and id_tenant = v_tenant and activo
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    -- Un empleado solo puede registrar en su propia área.
    if v_rol = 'empleado' and p_area is distinct from v_mi_area then
        raise exception 'area_no_autorizada: solo puede registrar en su área' using errcode = 'P0001';
    end if;

    -- El insumo debe ser del tenant y estar activo. El lock se toma aquí y
    -- lo re-toma la interna (misma transacción: no hay carrera posible).
    perform 1 from public.insumos
     where id = p_insumo and id_tenant = v_tenant and activo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    -- fecha_utc = now(): los clientes no backdatean.
    return public.interno_registrar_movimiento(
        auth.uid(), p_insumo, p_tipo, p_cantidad, p_area, p_observaciones);
end;
$$;

-- ---------------------------------------------------------------------
-- ajustar_stock (PÚBLICA): solo administradores. Fija el stock a un valor
-- absoluto (conteo físico) y deja movimiento 'ajuste' con la diferencia;
-- opcionalmente referencia al movimiento que corrige.
-- ---------------------------------------------------------------------
create or replace function public.ajustar_stock(
    p_insumo              uuid,
    p_area                uuid,
    p_nuevo_stock         integer,
    p_observaciones       text default null,
    p_movimiento_original uuid default null
)
returns public.movimientos
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
    v_tenant uuid;
begin
    select id_tenant into v_tenant
      from public.perfiles
     where id = auth.uid() and rol = 'administrador' and activo;
    if v_tenant is null then
        raise exception 'no_autorizado: solo administradores ajustan stock' using errcode = 'P0001';
    end if;

    if not exists (
        select 1 from public.areas where id = p_area and id_tenant = v_tenant and activo
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    perform 1 from public.insumos
     where id = p_insumo and id_tenant = v_tenant and activo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    return public.interno_ajustar_stock(
        auth.uid(), p_insumo, p_area, p_nuevo_stock, p_observaciones,
        now(), p_movimiento_original);
end;
$$;

-- ---------------------------------------------------------------------
-- interno_revocar_sesiones: cierra TODAS las sesiones de un usuario
-- borrando sus sesiones y refresh tokens. La usa resetear-contrasena
-- (service_role) para que un reset expulse de verdad a quien tenga la
-- cuenta abierta. Vive en SQL porque GoTrue no expone una ruta admin de
-- logout-por-id estable entre versiones.
-- ---------------------------------------------------------------------
create or replace function public.interno_revocar_sesiones(p_usuario uuid)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
    -- refresh_tokens.user_id es varchar (herencia de GoTrue), sessions.user_id es uuid.
    delete from auth.refresh_tokens where user_id = p_usuario::text;
    delete from auth.sessions where user_id = p_usuario;
$$;

-- ---------------------------------------------------------------------
-- Grants: las públicas para authenticated; las internas SOLO owner (las
-- usan el seed y las públicas; ni anon ni authenticated pueden tocarlas).
-- interno_revocar_sesiones además para service_role (Edge Functions).
-- ---------------------------------------------------------------------
grant execute on function public.registrar_movimiento(uuid, public.tipo_movimiento, integer, uuid, text) to authenticated;
grant execute on function public.ajustar_stock(uuid, uuid, integer, text, uuid) to authenticated;
grant execute on function public.marcar_contrasena_cambiada() to authenticated;

revoke execute on function public.registrar_movimiento(uuid, public.tipo_movimiento, integer, uuid, text) from anon, public;
revoke execute on function public.ajustar_stock(uuid, uuid, integer, text, uuid) from anon, public;
revoke execute on function public.interno_registrar_movimiento(uuid, uuid, public.tipo_movimiento, integer, uuid, text, timestamptz) from anon, authenticated, public;
revoke execute on function public.interno_ajustar_stock(uuid, uuid, uuid, integer, text, timestamptz, uuid) from anon, authenticated, public;

revoke execute on function public.interno_revocar_sesiones(uuid) from anon, authenticated, public;
grant execute on function public.interno_revocar_sesiones(uuid) to service_role;
