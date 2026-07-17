-- =====================================================================
-- 07_perfiles_lifecycle.sql — Ciclo de vida de usuarios.
-- Reglas: desactivar corta el acceso de inmediato; los perfiles con
-- historial no se borran (integridad del ledger); un empleado siempre
-- tiene área. Incluye characterization de un hueco conocido.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(7);

select tests.fixture_base();

-- El empleado genera historial (esto lo convierte en imborrable).
select tests.como(tests.empleado_a());
select public.registrar_movimiento(
    tests.insumo_guantes(), 'salida', 2, tests.area_almacen(), 'fixture lifecycle');

-- --- Perfiles con movimientos no se borran (RESTRICT) ---------------------
select tests.como_postgres();

select throws_ok($$
    delete from public.perfiles where id = tests.empleado_a()
$$, '23503', null, 'perfil con movimientos no se borra (FK RESTRICT protege el ledger)');

-- La cadena completa: borrar la cuenta Auth dispara CASCADE a perfiles,
-- que choca con el RESTRICT de movimientos. Documenta el diseño actual:
-- un usuario con historial NO puede salir de auth.users; el camino es
-- desactivarlo (activo = false).
select throws_ok($$
    delete from auth.users where id = tests.empleado_a()
$$, '23503', null, 'borrar la cuenta Auth de un usuario con historial también falla');

-- --- Desactivar corta el acceso de inmediato -------------------------------
update public.perfiles set activo = false where id = tests.empleado_a();

select tests.como(tests.empleado_a());
select is((select count(*) from public.insumos), 0::bigint,
    'usuario desactivado no ve nada (helpers filtran por activo)');
select is((select count(*) from public.tenants), 0::bigint,
    'usuario desactivado no ve ni su tenant');

-- --- HUECO CONOCIDO (characterization; la Fase 2 lo blinda) ----------------
-- perfiles.email es una copia denormalizada de auth.users.email, pero HOY un
-- admin puede reescribirla por PostgREST y desincronizarla del correo real
-- de login. La Fase 2 la vuelve inmutable post-insert; entonces este
-- lives_ok debe pasar a throws_ok.
select tests.como(tests.admin_a());
select lives_ok($$
    update public.perfiles set email = 'desincronizado@test.local'
    where id = tests.empleado_a()
$$, 'HUECO conocido: el admin puede desincronizar perfiles.email de auth.users');
select is((select email from public.perfiles where id = tests.empleado_a()),
    'desincronizado@test.local', 'la desincronización efectivamente ocurre (hoy)');

-- --- Un empleado siempre tiene área ----------------------------------------
select throws_ok($$
    insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Sin Área', 'empleado', null)
$$, '23514', null, 'empleado sin área rechazado (CHECK empleado_con_area)');

select * from finish();
rollback;
