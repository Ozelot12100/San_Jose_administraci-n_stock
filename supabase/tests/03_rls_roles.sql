-- =====================================================================
-- 03_rls_roles.sql — Autorización por rol dentro del tenant.
-- Regla de negocio: solo administradores gestionan catálogos (áreas,
-- proveedores, insumos) y usuarios. El empleado solo lee.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(15);

select tests.fixture_base();

-- --- El EMPLEADO no escribe catálogos ---------------------------------
select tests.como(tests.empleado_a());

select throws_ok($$
    insert into public.insumos (tenant_id, nombre) values (tests.tenant_a(), 'ZZ Hackeo insumo')
$$, '42501', null, 'empleado no inserta insumos');

select throws_ok($$
    insert into public.areas (tenant_id, nombre) values (tests.tenant_a(), 'ZZ Hackeo área')
$$, '42501', null, 'empleado no inserta áreas');

select throws_ok($$
    insert into public.proveedores (tenant_id, nombre) values (tests.tenant_a(), 'ZZ Hackeo prov')
$$, '42501', null, 'empleado no inserta proveedores');

select throws_ok($$
    insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Colado', 'empleado', tests.area_almacen())
$$, '42501', null, 'empleado no inserta perfiles');

-- Empleado intenta auto-ascenderse: la política UPDATE es solo-admin,
-- así que el UPDATE afecta 0 filas y el rol queda intacto.
update public.perfiles set rol = 'administrador' where id = tests.empleado_a();
select is((select rol from public.perfiles where id = tests.empleado_a()),
    'empleado'::public.rol_usuario, 'empleado no puede auto-ascenderse (0 filas afectadas)');

-- Empleado intenta borrar el perfil del admin: 0 filas.
delete from public.perfiles where id = tests.admin_a();
select is((select count(*) from public.perfiles where id = tests.admin_a()), 1::bigint,
    'empleado no puede borrar perfiles');

-- --- El ADMIN sí gestiona catálogos y usuarios -------------------------
select tests.como(tests.admin_a());

select lives_ok($$
    insert into public.areas (tenant_id, nombre) values (tests.tenant_a(), 'ZZ Área nueva')
$$, 'admin crea áreas');

select lives_ok($$
    insert into public.proveedores (tenant_id, nombre) values (tests.tenant_a(), 'ZZ Prov nuevo')
$$, 'admin crea proveedores');

-- Alta de insumo SIN tocar stock (0005: la columna stock no es insertable;
-- el stock inicial entra por la RPC como movimiento 'entrada').
select lives_ok($$
    insert into public.insumos (tenant_id, nombre, unidad, stock_minimo)
    values (tests.tenant_a(), 'ZZ Insumo nuevo', 'unidad', 3)
$$, 'admin crea insumos (sin columna stock)');

select lives_ok($$
    insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Nuevo Empleado', 'empleado', tests.area_almacen())
$$, 'admin da de alta perfiles de su tenant');

select is((select count(*) from public.perfiles where id = tests.sin_perfil_a()), 1::bigint,
    'el perfil recién creado existe');

select lives_ok($$
    update public.perfiles set nombre_completo = 'ZZ Empleado Renombrado'
    where id = tests.empleado_a()
$$, 'admin edita perfiles ajenos');

-- El admin NO puede borrar su propia fila (id <> auth.uid() en la política).
delete from public.perfiles where id = tests.admin_a();
select is((select count(*) from public.perfiles where id = tests.admin_a()), 1::bigint,
    'admin no puede borrar su propio perfil');

-- Pero sí el de otro usuario sin movimientos.
select lives_ok($$
    delete from public.perfiles where id = tests.sin_perfil_a()
$$, 'admin borra un perfil ajeno sin movimientos');
select is((select count(*) from public.perfiles where id = tests.sin_perfil_a()), 0::bigint,
    'el perfil borrado ya no existe');

select * from finish();
rollback;
