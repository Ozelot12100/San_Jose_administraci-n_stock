-- =====================================================================
-- 00_helpers.sql — Infraestructura de la suite pgTAP.
--
-- Este archivo hace COMMIT a propósito: instala pgTAP y el esquema
-- `tests` (funciones de fixture y suplantación de usuarios) para que
-- los archivos siguientes puedan usarlos. Los DATOS de fixture, en
-- cambio, se crean dentro de cada test y se revierten con su rollback:
-- la base local no acumula basura entre corridas.
--
-- Todos los UUID del universo de pruebas son fijos y legibles:
--   aaaaaaaa-* = tenant A (la clínica bajo prueba)
--   bbbbbbbb-* = tenant B (la clínica rival, para aislamiento)
-- Segundo grupo del UUID: 0000 usuarios/tenant, 1111 áreas,
-- 2222 proveedores, 3333 insumos.
-- =====================================================================
begin;
set local search_path = public, extensions;

create extension if not exists pgtap with schema extensions;

drop schema if exists tests cascade;
create schema tests;

-- ---------------------------------------------------------------------
-- Constantes del universo de pruebas
-- ---------------------------------------------------------------------
create function tests.tenant_a()      returns uuid language sql immutable as $$ select 'aaaaaaaa-0000-0000-0000-0000000000aa'::uuid $$;
create function tests.tenant_b()      returns uuid language sql immutable as $$ select 'bbbbbbbb-0000-0000-0000-0000000000bb'::uuid $$;
create function tests.admin_a()       returns uuid language sql immutable as $$ select 'aaaaaaaa-0000-0000-0000-000000000001'::uuid $$;
create function tests.empleado_a()    returns uuid language sql immutable as $$ select 'aaaaaaaa-0000-0000-0000-000000000002'::uuid $$;
create function tests.sin_perfil_a()  returns uuid language sql immutable as $$ select 'aaaaaaaa-0000-0000-0000-000000000003'::uuid $$;
create function tests.admin_b()       returns uuid language sql immutable as $$ select 'bbbbbbbb-0000-0000-0000-000000000001'::uuid $$;
create function tests.area_almacen()  returns uuid language sql immutable as $$ select 'aaaaaaaa-1111-0000-0000-000000000001'::uuid $$;
create function tests.area_urgencias() returns uuid language sql immutable as $$ select 'aaaaaaaa-1111-0000-0000-000000000002'::uuid $$;
create function tests.area_b()        returns uuid language sql immutable as $$ select 'bbbbbbbb-1111-0000-0000-000000000001'::uuid $$;
create function tests.proveedor_a()   returns uuid language sql immutable as $$ select 'aaaaaaaa-2222-0000-0000-000000000001'::uuid $$;
-- Insumos del tenant A con stocks conocidos (los tests dependen de ellos):
--   guantes  stock 40  min 10  (holgado)
--   jeringas stock  8  min 20  (bajo mínimo desde el arranque)
--   gasas    stock 120 min 30  (holgado)
create function tests.insumo_guantes()  returns uuid language sql immutable as $$ select 'aaaaaaaa-3333-0000-0000-000000000001'::uuid $$;
create function tests.insumo_jeringas() returns uuid language sql immutable as $$ select 'aaaaaaaa-3333-0000-0000-000000000002'::uuid $$;
create function tests.insumo_gasas()    returns uuid language sql immutable as $$ select 'aaaaaaaa-3333-0000-0000-000000000003'::uuid $$;
-- Insumo del tenant B, bajo mínimo (stock 2, min 5): la vista de alertas
-- de B debe mostrarlo a B y jamás a A.
create function tests.insumo_b()        returns uuid language sql immutable as $$ select 'bbbbbbbb-3333-0000-0000-000000000001'::uuid $$;

-- ---------------------------------------------------------------------
-- Alta mínima en auth.users: suficiente para las FK y auth.uid().
-- Estos usuarios jamás inician sesión por GoTrue (todo se revierte).
-- ---------------------------------------------------------------------
create function tests.crear_usuario_auth(p_id uuid, p_email text)
returns void language sql as $$
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password,
                            email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                            created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', p_id,
            'authenticated', 'authenticated', p_email,
            extensions.crypt('Test123!', extensions.gen_salt('bf')),
            now(), '{"provider":"email","providers":["email"]}', '{}', now(), now());
$$;

-- ---------------------------------------------------------------------
-- Fixture base: dos tenants completos e independientes del seed demo.
-- Cada archivo de test la invoca dentro de su transacción.
-- ---------------------------------------------------------------------
create function tests.fixture_base()
returns void language plpgsql as $$
begin
    insert into public.tenants (id, nombre, slug) values
        (tests.tenant_a(), 'ZZ Test Clínica A', 'zz-test-a'),
        (tests.tenant_b(), 'ZZ Test Clínica B', 'zz-test-b');

    insert into public.areas (id, id_tenant, nombre) values
        (tests.area_almacen(),   tests.tenant_a(), 'ZZ Almacén'),
        (tests.area_urgencias(), tests.tenant_a(), 'ZZ Urgencias'),
        (tests.area_b(),         tests.tenant_b(), 'ZZ Área B');

    insert into public.proveedores (id, id_tenant, nombre) values
        (tests.proveedor_a(), tests.tenant_a(), 'ZZ Proveedor Test');

    insert into public.insumos (id, id_tenant, nombre, unidad, stock, stock_minimo, id_proveedor) values
        (tests.insumo_guantes(),  tests.tenant_a(), 'ZZ Guantes',  'caja',    40, 10, null),
        (tests.insumo_jeringas(), tests.tenant_a(), 'ZZ Jeringas', 'unidad',   8, 20, tests.proveedor_a()),
        (tests.insumo_gasas(),    tests.tenant_a(), 'ZZ Gasas',    'paquete', 120, 30, null),
        (tests.insumo_b(),        tests.tenant_b(), 'ZZ Insumo B', 'unidad',   2,  5, null);

    perform tests.crear_usuario_auth(tests.admin_a(),      'zz-admin-a@test.local');
    perform tests.crear_usuario_auth(tests.empleado_a(),   'zz-empleado-a@test.local');
    perform tests.crear_usuario_auth(tests.sin_perfil_a(), 'zz-sin-perfil@test.local');
    perform tests.crear_usuario_auth(tests.admin_b(),      'zz-admin-b@test.local');

    insert into public.perfiles (id, id_tenant, email, nombre_completo, rol, id_area) values
        (tests.admin_a(),    tests.tenant_a(), 'zz-admin-a@test.local',    'ZZ Admin A',    'administrador', null),
        (tests.empleado_a(), tests.tenant_a(), 'zz-empleado-a@test.local', 'ZZ Empleado A', 'empleado',      tests.area_almacen()),
        (tests.admin_b(),    tests.tenant_b(), 'zz-admin-b@test.local',    'ZZ Admin B',    'administrador', null);
    -- sin_perfil_a queda a propósito con cuenta Auth pero SIN perfil.
end;
$$;

-- ---------------------------------------------------------------------
-- Suplantación de usuarios (mismo mecanismo que usa PostgREST):
-- rol de BD + claims JWT locales a la transacción.
-- ---------------------------------------------------------------------
create function tests.como(p_usuario uuid)
returns void language plpgsql as $$
begin
    perform set_config('role', 'authenticated', true);
    perform set_config('request.jwt.claims',
        json_build_object('sub', p_usuario, 'role', 'authenticated')::text, true);
end;
$$;

create function tests.como_anon()
returns void language plpgsql as $$
begin
    perform set_config('role', 'anon', true);
    perform set_config('request.jwt.claims', '', true);
end;
$$;

-- Volver a postgres (session_user es postgres: siempre puede regresar).
create function tests.como_postgres()
returns void language plpgsql as $$
begin
    perform set_config('role', 'postgres', true);
    perform set_config('request.jwt.claims', '', true);
end;
$$;

grant usage on schema tests to authenticated, anon;
grant execute on all functions in schema tests to authenticated, anon;

select plan(1);
select ok(true, 'helpers de test instalados (esquema tests + pgTAP)');
select * from finish();
commit;
