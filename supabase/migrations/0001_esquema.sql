-- =====================================================================
-- 0001_esquema.sql — Esquema base multi-tenant (baseline v2).
--
-- Consolida y reemplaza las migraciones v1 0001-0005 (archivadas en
-- legacy/migrations_v1/) con los arreglos horneados de raíz:
--   * Naming unificado: TODAS las FK usan prefijo id_* (id_tenant incluido).
--   * movimientos pierde creado_en: fecha_utc ES la fecha del evento; el
--     backdating legítimo (seed/import) entra por las funciones internas.
--   * id_movimiento_ajustado deja de ser columna muerta: la rellena
--     ajustar_stock (trazabilidad ajuste -> movimiento original) y tiene índice.
--   * Índice para reportes por usuario (movimientos_usuario_fecha_idx).
--   * Fuera los índices parciales redundantes de areas/proveedores (los
--     unique(id_tenant, nombre) ya cubren esas búsquedas).
--
-- Claves uuid, fechas timestamptz en UTC, enums nativos, id_tenant en
-- todas las tablas de negocio. Movimientos como ledger inmutable.
-- =====================================================================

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
    id_tenant  uuid        not null references public.tenants (id) on delete restrict,
    nombre     text        not null,
    activo     boolean     not null default true,
    creado_en  timestamptz not null default now(),
    constraint areas_nombre_no_vacio check (length(trim(nombre)) > 0),
    constraint areas_nombre_unico_por_tenant unique (id_tenant, nombre)
);

-- ---------------------------------------------------------------------
-- proveedores
-- ---------------------------------------------------------------------
create table public.proveedores (
    id         uuid        primary key default gen_random_uuid(),
    id_tenant  uuid        not null references public.tenants (id) on delete restrict,
    nombre     text        not null,
    telefono   text,
    direccion  text,
    activo     boolean     not null default true,
    creado_en  timestamptz not null default now(),
    constraint proveedores_nombre_no_vacio check (length(trim(nombre)) > 0),
    constraint proveedores_direccion_max   check (direccion is null or length(direccion) <= 300),
    constraint proveedores_nombre_unico_por_tenant unique (id_tenant, nombre)
);

-- ---------------------------------------------------------------------
-- perfiles: extiende auth.users con datos de negocio (tenant, rol, área).
-- id = auth.users.id (1:1). Los perfiles NO se borran (trigger en 0002):
-- el ledger los referencia; el camino de baja es activo = false.
-- ---------------------------------------------------------------------
create table public.perfiles (
    id                       uuid        primary key references auth.users (id) on delete cascade,
    id_tenant                uuid        not null references public.tenants (id) on delete restrict,
    -- email denormalizado desde auth.users: el cliente no puede leer auth.users
    -- y el admin necesita ver con qué correo entra cada quien. Inmutable
    -- post-insert (trigger en 0002): la fuente de verdad es Auth.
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
create index perfiles_tenant_idx on public.perfiles (id_tenant);
create index perfiles_area_idx   on public.perfiles (id_area);

-- ---------------------------------------------------------------------
-- insumos: stock denormalizado pero protegido por CHECK, por grants de
-- columna (0002) y por las RPC (0003): el saldo solo se mueve por el ledger.
-- ---------------------------------------------------------------------
create table public.insumos (
    id            uuid        primary key default gen_random_uuid(),
    id_tenant     uuid        not null references public.tenants (id) on delete restrict,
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
    constraint insumos_nombre_unico_por_tenant unique (id_tenant, nombre)
);
create index insumos_tenant_stock_idx on public.insumos (id_tenant, activo, stock);
create index insumos_proveedor_idx    on public.insumos (id_proveedor);

-- ---------------------------------------------------------------------
-- movimientos: LEDGER INMUTABLE. Sin update/delete (RLS + revokes en 0002).
-- fecha_utc es la fecha del evento de negocio: para los clientes siempre
-- es now() (lo imponen las RPC públicas); el seed y el import histórico
-- pueden backdatear vía las funciones internas.
-- Correcciones: tipo 'ajuste' con id_movimiento_ajustado apuntando al
-- movimiento que se corrige (lo rellena ajustar_stock).
-- ---------------------------------------------------------------------
create table public.movimientos (
    id                     uuid        primary key default gen_random_uuid(),
    id_tenant              uuid        not null references public.tenants (id) on delete restrict,
    tipo                   public.tipo_movimiento not null,
    cantidad               integer     not null,
    fecha_utc              timestamptz not null default now(),
    id_insumo              uuid        not null references public.insumos (id)    on delete restrict,
    id_usuario             uuid        not null references public.perfiles (id)   on delete restrict,
    id_area                uuid        not null references public.areas (id)      on delete restrict,
    id_movimiento_ajustado uuid        references public.movimientos (id) on delete restrict,
    observaciones          text,
    constraint movimientos_cantidad_positiva check (cantidad > 0),
    constraint movimientos_observaciones_max check (observaciones is null or length(observaciones) <= 300),
    -- Solo los ajustes referencian a un movimiento original.
    constraint movimientos_ajustado_solo_en_ajustes
        check (id_movimiento_ajustado is null or tipo = 'ajuste')
);
create index movimientos_tenant_fecha_idx  on public.movimientos (id_tenant, fecha_utc desc);
create index movimientos_insumo_fecha_idx  on public.movimientos (id_insumo, fecha_utc desc);
create index movimientos_area_idx          on public.movimientos (id_area);
create index movimientos_usuario_fecha_idx on public.movimientos (id_usuario, fecha_utc desc);
create index movimientos_ajustado_idx      on public.movimientos (id_movimiento_ajustado)
    where id_movimiento_ajustado is not null;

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

-- ---------------------------------------------------------------------
-- Vista de alertas: PostgREST no puede comparar columna contra columna
-- (stock <= stock_minimo). security_invoker: respeta la RLS subyacente.
-- ---------------------------------------------------------------------
create view public.insumos_bajo_stock
with (security_invoker = true) as
    select i.*,
           p.nombre as proveedor_nombre
      from public.insumos i
      left join public.proveedores p on p.id = i.id_proveedor
     where i.activo
       and i.stock <= i.stock_minimo;
