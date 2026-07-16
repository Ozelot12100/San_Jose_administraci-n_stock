-- =====================================================================
-- 0001_esquema.sql  —  Esquema base multi-tenant (Postgres / Supabase)
-- Sistema de inventario San José. Reemplaza el esquema MySQL legacy.
-- Claves uuid, fechas timestamptz en UTC, enums nativos, tenant_id en
-- todas las tablas de negocio. Movimientos como ledger inmutable.
-- =====================================================================

-- Enums de dominio (sustituyen los strings libres del legacy)
create type public.rol_usuario     as enum ('administrador', 'empleado');
create type public.tipo_movimiento as enum ('entrada', 'salida', 'ajuste');

-- ---------------------------------------------------------------------
-- tenants: cada clínica es un inquilino aislado por RLS.
-- ---------------------------------------------------------------------
create table public.tenants (
    id         uuid        primary key default gen_random_uuid(),
    nombre     text        not null,
    slug       text        not null unique,
    activo     boolean     not null default true,
    creado_en  timestamptz not null default now(),
    constraint tenants_nombre_no_vacio check (length(trim(nombre)) > 0),
    constraint tenants_slug_formato    check (slug ~ '^[a-z0-9][a-z0-9-]{1,48}[a-z0-9]$')
);

-- ---------------------------------------------------------------------
-- areas
-- ---------------------------------------------------------------------
create table public.areas (
    id         uuid        primary key default gen_random_uuid(),
    tenant_id  uuid        not null references public.tenants (id) on delete restrict,
    nombre     text        not null,
    activo     boolean     not null default true,
    creado_en  timestamptz not null default now(),
    constraint areas_nombre_no_vacio check (length(trim(nombre)) > 0),
    constraint areas_nombre_unico_por_tenant unique (tenant_id, nombre)
);
create index areas_tenant_idx on public.areas (tenant_id) where activo;

-- ---------------------------------------------------------------------
-- proveedores
-- ---------------------------------------------------------------------
create table public.proveedores (
    id         uuid        primary key default gen_random_uuid(),
    tenant_id  uuid        not null references public.tenants (id) on delete restrict,
    nombre     text        not null,
    telefono   text,
    direccion  text,
    activo     boolean     not null default true,
    creado_en  timestamptz not null default now(),
    constraint proveedores_nombre_no_vacio check (length(trim(nombre)) > 0),
    constraint proveedores_direccion_max   check (direccion is null or length(direccion) <= 300),
    constraint proveedores_nombre_unico_por_tenant unique (tenant_id, nombre)
);
create index proveedores_tenant_idx on public.proveedores (tenant_id) where activo;

-- ---------------------------------------------------------------------
-- perfiles: extiende auth.users con datos de negocio (tenant, rol, área).
-- id = auth.users.id  (1:1). Al borrar el usuario de Auth, cae el perfil.
-- ---------------------------------------------------------------------
create table public.perfiles (
    id                       uuid        primary key references auth.users (id) on delete cascade,
    tenant_id                uuid        not null references public.tenants (id) on delete restrict,
    -- email denormalizado desde auth.users: el cliente no puede leer auth.users
    -- y el admin necesita ver con qué correo entra cada quien.
    email                    text        not null,
    nombre_completo          text        not null,
    rol                      public.rol_usuario not null default 'empleado',
    id_area                  uuid        references public.areas (id) on delete restrict,
    activo                   boolean     not null default true,
    debe_cambiar_contrasena  boolean     not null default false,
    creado_en                timestamptz not null default now(),
    constraint perfiles_nombre_no_vacio check (length(trim(nombre_completo)) > 0),
    -- Un empleado debe tener área; un administrador puede no tenerla (ve todo el tenant).
    constraint perfiles_empleado_con_area check (rol = 'administrador' or id_area is not null)
);
create index perfiles_tenant_idx on public.perfiles (tenant_id);
create index perfiles_area_idx   on public.perfiles (id_area);

-- ---------------------------------------------------------------------
-- insumos: stock denormalizado pero protegido por CHECK y por la RPC.
-- ---------------------------------------------------------------------
create table public.insumos (
    id            uuid        primary key default gen_random_uuid(),
    tenant_id     uuid        not null references public.tenants (id) on delete restrict,
    nombre        text        not null,
    descripcion   text,
    unidad        text,
    stock         integer     not null default 0,
    stock_minimo  integer     not null default 0,
    id_proveedor  uuid        references public.proveedores (id) on delete restrict,
    activo        boolean     not null default true,
    creado_en     timestamptz not null default now(),
    actualizado_en timestamptz not null default now(),
    constraint insumos_nombre_no_vacio  check (length(trim(nombre)) > 0),
    constraint insumos_stock_no_negativo         check (stock >= 0),
    constraint insumos_stock_minimo_no_negativo  check (stock_minimo >= 0),
    constraint insumos_descripcion_max  check (descripcion is null or length(descripcion) <= 500),
    constraint insumos_nombre_unico_por_tenant unique (tenant_id, nombre)
);
create index insumos_tenant_stock_idx on public.insumos (tenant_id, activo, stock);
create index insumos_proveedor_idx    on public.insumos (id_proveedor);

-- ---------------------------------------------------------------------
-- movimientos: LEDGER INMUTABLE. Sin update/delete (RLS lo impide).
-- Correcciones vía tipo 'ajuste' que referencia al movimiento original.
-- ---------------------------------------------------------------------
create table public.movimientos (
    id                     uuid        primary key default gen_random_uuid(),
    tenant_id              uuid        not null references public.tenants (id) on delete restrict,
    tipo                   public.tipo_movimiento not null,
    cantidad               integer     not null,
    fecha_utc              timestamptz not null default now(),
    id_insumo              uuid        not null references public.insumos (id)    on delete restrict,
    id_usuario             uuid        not null references public.perfiles (id)   on delete restrict,
    id_area                uuid        not null references public.areas (id)      on delete restrict,
    id_movimiento_ajustado uuid        references public.movimientos (id) on delete restrict,
    observaciones          text,
    creado_en              timestamptz not null default now(),
    constraint movimientos_cantidad_positiva check (cantidad > 0),
    constraint movimientos_observaciones_max check (observaciones is null or length(observaciones) <= 300)
);
create index movimientos_tenant_fecha_idx on public.movimientos (tenant_id, fecha_utc desc);
create index movimientos_insumo_fecha_idx on public.movimientos (id_insumo, fecha_utc desc);
create index movimientos_area_idx         on public.movimientos (id_area);

-- ---------------------------------------------------------------------
-- Trigger: mantener insumos.actualizado_en en cada UPDATE.
-- ---------------------------------------------------------------------
create or replace function public.tocar_actualizado_en()
returns trigger
language plpgsql
as $$
begin
    new.actualizado_en := now();
    return new;
end;
$$;

create trigger insumos_actualizado_en
    before update on public.insumos
    for each row
    execute function public.tocar_actualizado_en();
