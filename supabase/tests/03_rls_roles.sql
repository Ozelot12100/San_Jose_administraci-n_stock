-- =====================================================================
-- 03_rls_roles.sql — Autorización por rol dentro del tenant.
-- Reglas: solo administradores gestionan catálogos (áreas, proveedores,
-- insumos) y usuarios; el empleado solo lee. Los perfiles NUNCA se
-- borran desde el cliente (la baja es activo = false) y nadie se cambia
-- a sí mismo rol ni activo.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(17);

select tests.fixture_base();

-- --- El EMPLEADO no escribe catálogos ---------------------------------
select tests.como(tests.empleado_a());

select throws_ok($$
    insert into public.insumos (id_tenant, nombre) values (tests.tenant_a(), 'ZZ Hackeo insumo')
$$, '42501', null, 'empleado no inserta insumos');

select throws_ok($$
    insert into public.areas (id_tenant, nombre) values (tests.tenant_a(), 'ZZ Hackeo área')
$$, '42501', null, 'empleado no inserta áreas');

select throws_ok($$
    insert into public.proveedores (id_tenant, nombre) values (tests.tenant_a(), 'ZZ Hackeo prov')
$$, '42501', null, 'empleado no inserta proveedores');

select throws_ok($$
    insert into public.perfiles (id, id_tenant, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Colado', 'empleado', tests.area_almacen())
$$, '42501', null, 'empleado no inserta perfiles');

-- Empleado intenta auto-ascenderse: la política UPDATE es solo-admin,
-- así que el UPDATE afecta 0 filas y el rol queda intacto.
update public.perfiles set rol = 'administrador' where id = tests.empleado_a();
select is((select rol from public.perfiles where id = tests.empleado_a()),
    'empleado'::public.rol_usuario, 'empleado no puede auto-ascenderse (0 filas afectadas)');

-- DELETE está revocado de tabla completa: ni siquiera llega a RLS.
select throws_ok($$
    delete from public.perfiles where id = tests.admin_a()
$$, '42501', null, 'empleado no puede borrar perfiles (DELETE revocado)');

-- --- El ADMIN sí gestiona catálogos y usuarios -------------------------
select tests.como(tests.admin_a());

select lives_ok($$
    insert into public.areas (id_tenant, nombre) values (tests.tenant_a(), 'ZZ Área nueva')
$$, 'admin crea áreas');

select lives_ok($$
    insert into public.proveedores (id_tenant, nombre) values (tests.tenant_a(), 'ZZ Prov nuevo')
$$, 'admin crea proveedores');

-- Alta de insumo SIN tocar stock (la columna stock no es insertable;
-- el stock inicial entra por la RPC como movimiento 'entrada').
select lives_ok($$
    insert into public.insumos (id_tenant, nombre, unidad, stock_minimo)
    values (tests.tenant_a(), 'ZZ Insumo nuevo', 'unidad', 3)
$$, 'admin crea insumos (sin columna stock)');

select lives_ok($$
    insert into public.perfiles (id, id_tenant, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Nuevo Empleado', 'empleado', tests.area_almacen())
$$, 'admin da de alta perfiles de su tenant');

select is((select count(*) from public.perfiles where id = tests.sin_perfil_a()), 1::bigint,
    'el perfil recién creado existe');

select lives_ok($$
    update public.perfiles set nombre_completo = 'ZZ Empleado Renombrado'
    where id = tests.empleado_a()
$$, 'admin edita perfiles ajenos');

-- Los perfiles no se borran desde el cliente: ni el propio ni los ajenos.
-- La baja es activo = false (el ledger referencia usuarios para siempre).
select throws_ok($$
    delete from public.perfiles where id = tests.admin_a()
$$, '42501', null, 'admin no puede borrar su propio perfil');

select throws_ok($$
    delete from public.perfiles where id = tests.sin_perfil_a()
$$, '42501', null, 'admin tampoco borra perfiles ajenos (la baja es activo=false)');

-- Nadie se toca a sí mismo rol ni activo: lo debe hacer OTRO admin
-- (evita quedarse sin administradores por accidente).
select throws_matching($$
    update public.perfiles set rol = 'empleado' where id = tests.admin_a()
$$, 'perfil_propio_protegido', 'admin no puede degradarse a sí mismo');

select throws_matching($$
    update public.perfiles set activo = false where id = tests.admin_a()
$$, 'perfil_propio_protegido', 'admin no puede desactivarse a sí mismo');

-- Pero la baja de OTROS sí funciona (es el flujo normal de la app).
select lives_ok($$
    update public.perfiles set activo = false where id = tests.sin_perfil_a()
$$, 'admin desactiva a otro usuario (la baja real)');

select * from finish();
rollback;
