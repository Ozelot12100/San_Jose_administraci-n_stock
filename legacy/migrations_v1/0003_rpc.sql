-- =====================================================================
-- 0003_rpc.sql  —  Operaciones de stock atómicas (SECURITY DEFINER)
-- Único camino para mover stock. Bloquea la fila del insumo (FOR UPDATE),
-- valida tenant/rol/área y escribe movimiento + stock en UNA transacción.
-- Reemplaza el PostMovimiento legacy que hacía dos SaveChanges sueltos.
-- =====================================================================

-- ---------------------------------------------------------------------
-- registrar_movimiento: entradas y salidas.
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
    v_tenant   uuid;
    v_rol      public.rol_usuario;
    v_mi_area  uuid;
    v_activo   boolean;
    v_stock    integer;
    v_nuevo    integer;
    v_mov      public.movimientos;
begin
    if p_tipo not in ('entrada', 'salida') then
        raise exception 'tipo_invalido: use ajustar_stock para ajustes' using errcode = 'P0001';
    end if;
    if p_cantidad is null or p_cantidad <= 0 then
        raise exception 'cantidad_invalida: debe ser mayor a cero' using errcode = 'P0001';
    end if;

    -- Identidad del llamante (SECURITY DEFINER salta RLS: validamos a mano)
    select tenant_id, rol, id_area, activo
      into v_tenant, v_rol, v_mi_area, v_activo
      from public.perfiles where id = auth.uid();
    if v_tenant is null then
        raise exception 'sin_perfil: usuario sin perfil asociado' using errcode = 'P0001';
    end if;
    if not v_activo then
        raise exception 'usuario_inactivo' using errcode = 'P0001';
    end if;

    -- El área destino debe existir, ser del tenant y estar activa
    if not exists (
        select 1 from public.areas
        where id = p_area and tenant_id = v_tenant and activo
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    -- Un empleado solo puede registrar en su propia área
    if v_rol = 'empleado' and p_area is distinct from v_mi_area then
        raise exception 'area_no_autorizada: solo puede registrar en su área' using errcode = 'P0001';
    end if;

    -- Bloqueo de la fila del insumo (serializa movimientos concurrentes)
    select stock into v_stock
      from public.insumos
     where id = p_insumo and tenant_id = v_tenant and activo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    if p_tipo = 'entrada' then
        v_nuevo := v_stock + p_cantidad;
    else -- salida
        if v_stock < p_cantidad then
            raise exception 'stock_insuficiente: hay % y se piden %', v_stock, p_cantidad using errcode = 'P0001';
        end if;
        v_nuevo := v_stock - p_cantidad;
    end if;

    insert into public.movimientos (tenant_id, tipo, cantidad, id_insumo, id_usuario, id_area, observaciones)
    values (v_tenant, p_tipo, p_cantidad, p_insumo, auth.uid(), p_area, p_observaciones)
    returning * into v_mov;

    update public.insumos set stock = v_nuevo where id = p_insumo;

    return v_mov;
end;
$$;

-- ---------------------------------------------------------------------
-- ajustar_stock: fija el stock a un valor absoluto (conteo físico) y deja
-- un movimiento tipo 'ajuste' con la diferencia como cantidad.
-- Solo administradores.
-- ---------------------------------------------------------------------
create or replace function public.ajustar_stock(
    p_insumo        uuid,
    p_area          uuid,
    p_nuevo_stock   integer,
    p_observaciones text default null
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

    select tenant_id into v_tenant
      from public.perfiles
     where id = auth.uid() and rol = 'administrador' and activo;
    if v_tenant is null then
        raise exception 'no_autorizado: solo administradores ajustan stock' using errcode = 'P0001';
    end if;

    if not exists (
        select 1 from public.areas where id = p_area and tenant_id = v_tenant and activo
    ) then
        raise exception 'area_invalida' using errcode = 'P0001';
    end if;

    select stock into v_stock
      from public.insumos
     where id = p_insumo and tenant_id = v_tenant and activo
     for update;
    if not found then
        raise exception 'insumo_inexistente' using errcode = 'P0001';
    end if;

    v_delta := p_nuevo_stock - v_stock;
    if v_delta = 0 then
        raise exception 'sin_cambio: el stock ya es %', p_nuevo_stock using errcode = 'P0001';
    end if;

    insert into public.movimientos (tenant_id, tipo, cantidad, id_insumo, id_usuario, id_area, observaciones)
    values (
        v_tenant, 'ajuste', abs(v_delta), p_insumo, auth.uid(), p_area,
        coalesce(p_observaciones, '') ||
        ' [ajuste ' || v_stock::text || ' -> ' || p_nuevo_stock::text || ']'
    )
    returning * into v_mov;

    update public.insumos set stock = p_nuevo_stock where id = p_insumo;

    return v_mov;
end;
$$;

-- Solo usuarios autenticados pueden invocar las RPC (RLS interna las protege)
grant execute on function public.registrar_movimiento(uuid, public.tipo_movimiento, integer, uuid, text) to authenticated;
grant execute on function public.ajustar_stock(uuid, uuid, integer, text) to authenticated;
grant execute on function public.marcar_contrasena_cambiada() to authenticated;
revoke execute on function public.registrar_movimiento(uuid, public.tipo_movimiento, integer, uuid, text) from anon, public;
revoke execute on function public.ajustar_stock(uuid, uuid, integer, text) from anon, public;
