-- =====================================================================
-- 01_esquema.sql — Contrato del esquema.
-- Documenta la forma actual de la base. Cuando la Fase 2 (squash a
-- baseline) cambie el esquema, el diff de ESTE archivo es la
-- especificación revisable del cambio.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(47);

-- Tablas y vista
select has_table('public', 'tenants',     'existe tabla tenants');
select has_table('public', 'areas',       'existe tabla areas');
select has_table('public', 'proveedores', 'existe tabla proveedores');
select has_table('public', 'perfiles',    'existe tabla perfiles');
select has_table('public', 'insumos',     'existe tabla insumos');
select has_table('public', 'movimientos', 'existe tabla movimientos');
select has_view ('public', 'insumos_bajo_stock', 'existe vista insumos_bajo_stock');

-- Enums de dominio
select has_enum('public', 'rol_usuario', 'existe enum rol_usuario');
select enum_has_labels('public', 'rol_usuario',
    array['administrador', 'empleado'], 'rol_usuario: administrador|empleado');
select has_enum('public', 'tipo_movimiento', 'existe enum tipo_movimiento');
select enum_has_labels('public', 'tipo_movimiento',
    array['entrada', 'salida', 'ajuste'], 'tipo_movimiento: entrada|salida|ajuste');

-- RLS activo en TODAS las tablas de negocio
select ok((select relrowsecurity from pg_class where oid = 'public.tenants'::regclass),     'RLS activo en tenants');
select ok((select relrowsecurity from pg_class where oid = 'public.areas'::regclass),       'RLS activo en areas');
select ok((select relrowsecurity from pg_class where oid = 'public.proveedores'::regclass), 'RLS activo en proveedores');
select ok((select relrowsecurity from pg_class where oid = 'public.perfiles'::regclass),    'RLS activo en perfiles');
select ok((select relrowsecurity from pg_class where oid = 'public.insumos'::regclass),     'RLS activo en insumos');
select ok((select relrowsecurity from pg_class where oid = 'public.movimientos'::regclass), 'RLS activo en movimientos');

-- Funciones del contrato (RPC públicas + internas + helpers de identidad)
select has_function('public', 'registrar_movimiento',         'existe RPC registrar_movimiento');
select has_function('public', 'ajustar_stock',                'existe RPC ajustar_stock');
select has_function('public', 'marcar_contrasena_cambiada',   'existe RPC marcar_contrasena_cambiada');
select has_function('public', 'interno_registrar_movimiento', 'existe interno_registrar_movimiento (corazón transaccional)');
select has_function('public', 'interno_ajustar_stock',        'existe interno_ajustar_stock (corazón transaccional)');
select has_function('public', 'interno_revocar_sesiones',     'existe interno_revocar_sesiones (reset expulsa sesiones)');
select has_function('public', 'mi_tenant_id',                 'existe helper mi_tenant_id');
select has_function('public', 'soy_admin',                    'existe helper soy_admin');

-- Columnas clave. Naming unificado: todas las FK son id_* (id_tenant incluido).
select has_column ('public', 'movimientos', 'id_tenant',              'movimientos.id_tenant existe (naming unificado)');
select has_column ('public', 'movimientos', 'fecha_utc',              'movimientos.fecha_utc existe (la fecha del evento)');
select hasnt_column('public', 'movimientos', 'creado_en',             'movimientos.creado_en NO existe (colapsada en fecha_utc)');
select has_column ('public', 'movimientos', 'id_movimiento_ajustado', 'movimientos.id_movimiento_ajustado existe (trazabilidad de ajustes)');
select has_column ('public', 'insumos',     'stock',                  'insumos.stock existe');
select has_column ('public', 'perfiles',    'debe_cambiar_contrasena','perfiles.debe_cambiar_contrasena existe');

-- Constraints de dominio críticas
select col_has_check('public', 'insumos', 'stock',       'insumos.stock tiene CHECK (>= 0)');
select col_has_check('public', 'movimientos', 'cantidad', 'movimientos.cantidad tiene CHECK (> 0)');

-- Topes de longitud/magnitud (0004): la red de la BD contra datos absurdos
-- aunque el cliente no valide (API directa, clientes viejos).
select ok(exists(select 1 from pg_constraint where conname = 'tenants_nombre_max'),        'tenants.nombre con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'areas_nombre_max'),          'areas.nombre con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'proveedores_nombre_max'),    'proveedores.nombre con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'proveedores_telefono_max'),  'proveedores.telefono con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'perfiles_nombre_max'),       'perfiles.nombre_completo con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'insumos_nombre_max'),        'insumos.nombre con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'insumos_unidad_max'),        'insumos.unidad con tope de longitud');
select ok(exists(select 1 from pg_constraint where conname = 'movimientos_cantidad_max'),  'movimientos.cantidad con tope de magnitud');

-- Índices de las rutas de consulta calientes
select has_index('public', 'movimientos', 'movimientos_tenant_fecha_idx',  'índice movimientos (tenant, fecha)');
select has_index('public', 'movimientos', 'movimientos_insumo_fecha_idx',  'índice movimientos (insumo, fecha)');
select has_index('public', 'movimientos', 'movimientos_usuario_fecha_idx', 'índice movimientos (usuario, fecha) — reportes por usuario');
select has_index('public', 'movimientos', 'movimientos_ajustado_idx',      'índice movimientos (ajustado) — trazabilidad');
select has_index('public', 'insumos',     'insumos_tenant_stock_idx',      'índice insumos (tenant, activo, stock)');
select has_index('public', 'perfiles',    'perfiles_tenant_idx',           'índice perfiles (tenant)');

select * from finish();
rollback;
