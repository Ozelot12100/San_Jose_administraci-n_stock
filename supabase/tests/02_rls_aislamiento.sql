-- =====================================================================
-- 02_rls_aislamiento.sql — Aislamiento multi-tenant.
-- Regla de negocio: cada clínica ve SOLO sus datos. Nada del tenant A
-- es visible ni escribible desde el tenant B, y anon no ve nada.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(9);

select tests.fixture_base();

-- Un movimiento real en el tenant A, para que "B no ve movimientos de A"
-- no sea trivialmente cierto por tabla vacía.
select tests.como(tests.admin_a());
select public.registrar_movimiento(
    tests.insumo_guantes(), 'entrada', 5, tests.area_almacen(), 'fixture aislamiento');

-- --- El admin del tenant B no ve NADA del tenant A -------------------
select tests.como(tests.admin_b());

select is((select count(*) from public.insumos     where id_tenant = tests.tenant_a()), 0::bigint,
    'B no ve insumos de A');
select is((select count(*) from public.perfiles    where id_tenant = tests.tenant_a()), 0::bigint,
    'B no ve perfiles de A');
select is((select count(*) from public.areas       where id_tenant = tests.tenant_a()), 0::bigint,
    'B no ve áreas de A');
select is((select count(*) from public.movimientos where id_tenant = tests.tenant_a()), 0::bigint,
    'B no ve movimientos de A');
select is((select count(*) from public.tenants     where id = tests.tenant_a()), 0::bigint,
    'B no ve la fila del tenant A');

-- --- B tampoco puede ESCRIBIR en A ------------------------------------
select throws_ok($$
    insert into public.insumos (id_tenant, nombre)
    values (tests.tenant_a(), 'ZZ Intruso')
$$, '42501', null, 'B no puede insertar insumos en A (RLS with check)');

-- --- El empleado de A sí ve su propio tenant, completo ----------------
select tests.como(tests.empleado_a());

select is((select count(*) from public.insumos where id_tenant = tests.tenant_a() and activo), 3::bigint,
    'empleado de A ve los 3 insumos de su tenant');
select is((select count(*) from public.tenants), 1::bigint,
    'empleado de A ve exactamente un tenant (el suyo)');

-- --- anon (sin sesión) no toca ninguna tabla de negocio ---------------
select tests.como_anon();
select throws_ok($$
    select count(*) from public.insumos
$$, '42501', null, 'anon no puede ni leer insumos');

select * from finish();
rollback;
