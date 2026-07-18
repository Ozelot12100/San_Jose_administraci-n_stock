-- =====================================================================
-- 0002_seguridad.sql — Identidad, RLS, grants y blindaje de perfiles.
-- El aislamiento entre clínicas (tenants) y la autorización por rol/área
-- se garantizan en la BASE DE DATOS, no en el cliente.
--
-- Cambios respecto a v1 (archivada en legacy/migrations_v1/):
--   * Fuera los helpers muertos mi_rol() y mi_area_id() (cero usos).
--   * Todas las políticas envuelven los helpers en (select ...): Postgres
--     los evalúa UNA vez por consulta (InitPlan) en vez de por fila.
--   * perfiles blindado por columna (patrón que v1-0005 aplicó a
--     insumos.stock): email e id_tenant no son editables por el cliente,
--     y un trigger impide borrar perfiles y auto-editarse rol/activo.
--   * revokes de truncate/references/trigger en todas las tablas.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Helpers SECURITY DEFINER: leen el perfil del usuario actual saltándose
-- RLS (evita recursión al usarlos dentro de las políticas de perfiles).
-- search_path vacío + nombres calificados = sin secuestro de search_path.
-- ---------------------------------------------------------------------
create or replace function public.mi_tenant_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
    -- Filtra por activo: un usuario desactivado pierde TODO acceso de inmediato.
    select id_tenant from public.perfiles where id = auth.uid() and activo;
$$;

create or replace function public.soy_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.perfiles
        where id = auth.uid() and rol = 'administrador' and activo
    );
$$;

-- Permite al propio usuario limpiar su bandera de cambio de contraseña
-- tras actualizarla en Supabase Auth (sin poder tocar rol/tenant/área).
create or replace function public.marcar_contrasena_cambiada()
returns void
language sql
volatile
security definer
set search_path = ''
as $$
    update public.perfiles
       set debe_cambiar_contrasena = false
     where id = auth.uid();
$$;

-- ---------------------------------------------------------------------
-- Activar RLS en todas las tablas
-- ---------------------------------------------------------------------
alter table public.tenants     enable row level security;
alter table public.perfiles    enable row level security;
alter table public.areas      enable row level security;
alter table public.proveedores enable row level security;
alter table public.insumos     enable row level security;
alter table public.movimientos enable row level security;

-- ---------------------------------------------------------------------
-- Grants. OJO: Supabase define ALTER DEFAULT PRIVILEGES que otorga ALL a
-- anon y authenticated sobre tablas nuevas de public. Lo que ENDURECE son
-- los REVOKE explícitos; los GRANT documentan la intención.
-- ---------------------------------------------------------------------
-- anon (sin sesión) no toca NINGUNA tabla de negocio.
revoke all on public.tenants, public.perfiles, public.areas,
              public.proveedores, public.insumos, public.movimientos
  from anon;

-- Nadie desde el cliente hace truncate/references/trigger.
revoke truncate, references, trigger
  on public.tenants, public.perfiles, public.areas,
     public.proveedores, public.insumos, public.movimientos
  from authenticated;

-- tenants: solo lectura (se administra desde el panel/servicio).
grant select on public.tenants to authenticated;
revoke insert, update, delete on public.tenants from authenticated;

-- movimientos: el ledger solo se escribe vía RPC SECURITY DEFINER.
grant select on public.movimientos to authenticated;
revoke insert, update, delete on public.movimientos from authenticated;

-- catálogos simples: CRUD sujeto a RLS (solo admin escribe, ver políticas).
grant select, insert, update, delete on public.areas       to authenticated;
grant select, insert, update, delete on public.proveedores to authenticated;

-- insumos: grants POR COLUMNA. `stock` no es escribible desde el cliente:
-- arranca en 0 (default) y solo se mueve por las RPC, así el alta con stock
-- inicial queda registrada como movimiento 'entrada' y nadie altera el
-- saldo sin dejar rastro (la amenaza real de un inventario clínico).
grant select on public.insumos to authenticated;
revoke insert, update, delete on public.insumos from authenticated;
grant insert (
    id_tenant, nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo
) on public.insumos to authenticated;
grant update (
    nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo, actualizado_en
) on public.insumos to authenticated;
grant delete on public.insumos to authenticated;

-- perfiles: grants POR COLUMNA. email e id_tenant NO son editables (email
-- vive en Auth y se desincronizaría; el tenant jamás se reasigna). DELETE
-- revocado del todo: la baja es activo = false (el ledger referencia
-- perfiles; ver trigger abajo).
grant select on public.perfiles to authenticated;
revoke insert, update, delete on public.perfiles from authenticated;
grant insert (
    id, id_tenant, email, nombre_completo, rol, id_area,
    activo, debe_cambiar_contrasena
) on public.perfiles to authenticated;
grant update (
    nombre_completo, rol, id_area, activo, debe_cambiar_contrasena
) on public.perfiles to authenticated;

-- La vista de alertas es de solo lectura.
grant select on public.insumos_bajo_stock to authenticated;

-- service_role (Edge Functions, BYPASSRLS): grants EXPLÍCITOS, sin depender
-- de los default privileges de la plataforma (la CLI local demostró que
-- pueden no aplicar). Mismo criterio de mínimo privilegio que authenticated:
--   * perfiles: leer, dar de alta y editar campos de negocio; email e
--     id_tenant siguen fuera (el trigger proteger_perfiles aplica igual).
--   * insumos.stock sigue sin ser escribible: el ledger es la única vía.
--   * movimientos/tenants: solo lectura (el ledger se escribe por RPC).
grant select on public.tenants     to service_role;
grant select on public.movimientos to service_role;
grant select, insert, update, delete on public.areas       to service_role;
grant select, insert, update, delete on public.proveedores to service_role;
grant select on public.insumos to service_role;
grant insert (
    id_tenant, nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo
) on public.insumos to service_role;
grant update (
    nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo, actualizado_en
) on public.insumos to service_role;
grant select on public.perfiles to service_role;
grant insert (
    id, id_tenant, email, nombre_completo, rol, id_area,
    activo, debe_cambiar_contrasena
) on public.perfiles to service_role;
grant update (
    nombre_completo, rol, id_area, activo, debe_cambiar_contrasena
) on public.perfiles to service_role;
grant select on public.insumos_bajo_stock to service_role;

-- ---------------------------------------------------------------------
-- Políticas RLS. Los helpers van envueltos en (select ...) para que el
-- plan los evalúe una sola vez por consulta (InitPlan), no por fila.
-- ---------------------------------------------------------------------
create policy tenants_select_propio on public.tenants
    for select to authenticated
    using (id = (select public.mi_tenant_id()));

create policy perfiles_select_tenant on public.perfiles
    for select to authenticated
    using (id_tenant = (select public.mi_tenant_id()));

create policy perfiles_insert_admin on public.perfiles
    for insert to authenticated
    with check ((select public.soy_admin())
                and id_tenant = (select public.mi_tenant_id()));

create policy perfiles_update_admin on public.perfiles
    for update to authenticated
    using ((select public.soy_admin())
           and id_tenant = (select public.mi_tenant_id()))
    with check ((select public.soy_admin())
                and id_tenant = (select public.mi_tenant_id()));

-- Catálogos: lectura para todo el tenant, escritura solo administradores.
create policy areas_select_tenant on public.areas
    for select to authenticated
    using (id_tenant = (select public.mi_tenant_id()));
create policy areas_write_admin on public.areas
    for all to authenticated
    using ((select public.soy_admin())
           and id_tenant = (select public.mi_tenant_id()))
    with check ((select public.soy_admin())
                and id_tenant = (select public.mi_tenant_id()));

create policy proveedores_select_tenant on public.proveedores
    for select to authenticated
    using (id_tenant = (select public.mi_tenant_id()));
create policy proveedores_write_admin on public.proveedores
    for all to authenticated
    using ((select public.soy_admin())
           and id_tenant = (select public.mi_tenant_id()))
    with check ((select public.soy_admin())
                and id_tenant = (select public.mi_tenant_id()));

create policy insumos_select_tenant on public.insumos
    for select to authenticated
    using (id_tenant = (select public.mi_tenant_id()));
create policy insumos_write_admin on public.insumos
    for all to authenticated
    using ((select public.soy_admin())
           and id_tenant = (select public.mi_tenant_id()))
    with check ((select public.soy_admin())
                and id_tenant = (select public.mi_tenant_id()));

-- movimientos: lectura para todo el tenant. NINGUNA política de escritura
-- => todo INSERT/UPDATE/DELETE directo queda denegado. El único camino es
-- la RPC registrar_movimiento / ajustar_stock (0003), que corre como owner.
create policy movimientos_select_tenant on public.movimientos
    for select to authenticated
    using (id_tenant = (select public.mi_tenant_id()));

-- ---------------------------------------------------------------------
-- Blindaje de perfiles a nivel de fila (lo que los grants de columna no
-- pueden expresar). Aplica a TODOS los roles, service_role incluido:
--   * Los perfiles no se borran: el ledger los referencia; la baja es
--     activo = false. (Borrar la cuenta en auth.users también cae aquí
--     por el ON DELETE CASCADE.)
--   * id, id_tenant y email son inmutables post-insert.
--   * Nadie se cambia a sí mismo rol ni activo (otro admin debe hacerlo).
-- Escape para mantenimiento consciente (scripts de operación):
--   set local app.mantenimiento_perfiles = 'on';
-- ---------------------------------------------------------------------
create or replace function public.proteger_perfiles()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if coalesce(current_setting('app.mantenimiento_perfiles', true), '') = 'on' then
        return coalesce(new, old);
    end if;

    if tg_op = 'DELETE' then
        raise exception
            'perfil_no_borrable: el historial referencia a los usuarios; desactívalo (activo = false)'
            using errcode = 'P0001';
    end if;

    if new.id <> old.id then
        raise exception 'perfil_id_inmutable' using errcode = 'P0001';
    end if;
    if new.id_tenant <> old.id_tenant then
        raise exception 'perfil_tenant_inmutable' using errcode = 'P0001';
    end if;
    if new.email <> old.email then
        raise exception
            'perfil_email_inmutable: el correo se gestiona en Auth, no aquí'
            using errcode = 'P0001';
    end if;
    if old.id = auth.uid()
       and (new.rol <> old.rol or new.activo <> old.activo) then
        raise exception
            'perfil_propio_protegido: otro administrador debe cambiar tu rol o desactivarte'
            using errcode = 'P0001';
    end if;

    return new;
end;
$$;

create trigger perfiles_proteger
    before update or delete on public.perfiles
    for each row
    execute function public.proteger_perfiles();
