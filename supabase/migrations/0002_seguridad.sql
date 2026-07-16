-- =====================================================================
-- 0002_seguridad.sql  —  Helpers de identidad + Row Level Security
-- El aislamiento entre clínicas (tenants) y la autorización por rol/área
-- se garantizan en la BASE DE DATOS, no en el cliente.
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
    select tenant_id from public.perfiles where id = auth.uid() and activo;
$$;

create or replace function public.mi_rol()
returns public.rol_usuario
language sql
stable
security definer
set search_path = ''
as $$
    select rol from public.perfiles where id = auth.uid() and activo;
$$;

create or replace function public.mi_area_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
    select id_area from public.perfiles where id = auth.uid() and activo;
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
alter table public.areas       enable row level security;
alter table public.proveedores enable row level security;
alter table public.insumos     enable row level security;
alter table public.movimientos enable row level security;

-- ---------------------------------------------------------------------
-- Grants base: authenticated opera sujeto a RLS; anon no accede a nada.
-- Los movimientos solo se ESCRIBEN vía RPC (SECURITY DEFINER), por eso
-- authenticated recibe únicamente SELECT sobre esa tabla.
-- ---------------------------------------------------------------------
-- OJO: Supabase define ALTER DEFAULT PRIVILEGES que otorga ALL a anon y
-- authenticated sobre tablas nuevas de public. Los GRANT de abajo documentan
-- la intención, pero lo que ENDURECE son los REVOKE explícitos que siguen.
grant select                         on public.tenants     to authenticated;
grant select, insert, update, delete on public.perfiles    to authenticated;
grant select, insert, update, delete on public.areas       to authenticated;
grant select, insert, update, delete on public.proveedores to authenticated;
grant select, insert, update, delete on public.insumos     to authenticated;
grant select                         on public.movimientos to authenticated;

-- anon (sin sesión) no toca NINGUNA tabla de negocio.
revoke all on public.tenants, public.perfiles, public.areas,
              public.proveedores, public.insumos, public.movimientos
  from anon;

-- El ledger solo se escribe vía RPC SECURITY DEFINER: quitar toda escritura
-- directa aunque exista un bug futuro en políticas RLS (defensa en profundidad).
revoke insert, update, delete, truncate, references, trigger
  on public.movimientos from authenticated;

-- tenants solo se administra desde el panel/servicio, nunca desde el cliente.
revoke insert, update, delete, truncate, references, trigger
  on public.tenants from authenticated;

-- ---------------------------------------------------------------------
-- tenants: cada quien ve solo su propia clínica.
-- ---------------------------------------------------------------------
create policy tenants_select_propio on public.tenants
    for select to authenticated
    using (id = public.mi_tenant_id());

-- ---------------------------------------------------------------------
-- perfiles: se ven los del mismo tenant; solo un admin gestiona usuarios.
-- ---------------------------------------------------------------------
create policy perfiles_select_tenant on public.perfiles
    for select to authenticated
    using (tenant_id = public.mi_tenant_id());

create policy perfiles_insert_admin on public.perfiles
    for insert to authenticated
    with check (public.soy_admin() and tenant_id = public.mi_tenant_id());

create policy perfiles_update_admin on public.perfiles
    for update to authenticated
    using (public.soy_admin() and tenant_id = public.mi_tenant_id())
    with check (public.soy_admin() and tenant_id = public.mi_tenant_id());

create policy perfiles_delete_admin on public.perfiles
    for delete to authenticated
    using (public.soy_admin() and tenant_id = public.mi_tenant_id() and id <> auth.uid());

-- ---------------------------------------------------------------------
-- Catálogos (areas / proveedores / insumos): lectura para todo el tenant,
-- escritura solo para administradores del tenant. Patrón idéntico.
-- ---------------------------------------------------------------------
create policy areas_select_tenant on public.areas
    for select to authenticated using (tenant_id = public.mi_tenant_id());
create policy areas_write_admin on public.areas
    for all to authenticated
    using (public.soy_admin() and tenant_id = public.mi_tenant_id())
    with check (public.soy_admin() and tenant_id = public.mi_tenant_id());

create policy proveedores_select_tenant on public.proveedores
    for select to authenticated using (tenant_id = public.mi_tenant_id());
create policy proveedores_write_admin on public.proveedores
    for all to authenticated
    using (public.soy_admin() and tenant_id = public.mi_tenant_id())
    with check (public.soy_admin() and tenant_id = public.mi_tenant_id());

create policy insumos_select_tenant on public.insumos
    for select to authenticated using (tenant_id = public.mi_tenant_id());
create policy insumos_write_admin on public.insumos
    for all to authenticated
    using (public.soy_admin() and tenant_id = public.mi_tenant_id())
    with check (public.soy_admin() and tenant_id = public.mi_tenant_id());

-- ---------------------------------------------------------------------
-- movimientos: lectura para todo el tenant. NINGUNA política de escritura
-- => todo INSERT/UPDATE/DELETE directo queda denegado. El único camino es
-- la RPC registrar_movimiento (0003), que corre como owner.
-- ---------------------------------------------------------------------
create policy movimientos_select_tenant on public.movimientos
    for select to authenticated
    using (tenant_id = public.mi_tenant_id());
