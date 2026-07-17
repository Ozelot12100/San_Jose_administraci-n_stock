-- =====================================================================
-- 07_perfiles_lifecycle.sql — Ciclo de vida de usuarios.
-- Reglas: desactivar corta el acceso de inmediato; los perfiles NO se
-- borran (trigger perfiles_proteger; la baja es activo = false) y aunque
-- se fuerce el modo mantenimiento el ledger sigue protegido por FK;
-- perfiles.email es inmutable (la fuente de verdad es Auth); un empleado
-- siempre tiene área.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(8);

select tests.fixture_base();

-- El empleado genera historial (queda referenciado por el ledger).
select tests.como(tests.empleado_a());
select public.registrar_movimiento(
    tests.insumo_guantes(), 'salida', 2, tests.area_almacen(), 'fixture lifecycle');

-- --- Los perfiles no se borran: trigger SIEMPRE, FK como última línea -----
select tests.como_postgres();

select throws_matching($$
    delete from public.perfiles where id = tests.empleado_a()
$$, 'perfil_no_borrable', 'ni postgres borra perfiles sin modo mantenimiento');

-- Borrar la cuenta Auth dispara CASCADE a perfiles y cae en el mismo trigger.
select throws_matching($$
    delete from auth.users where id = tests.empleado_a()
$$, 'perfil_no_borrable', 'borrar la cuenta Auth también está bloqueado');

-- Incluso en modo mantenimiento, el ledger protege con FK RESTRICT:
-- un usuario con movimientos es imborrable, punto.
set local app.mantenimiento_perfiles = 'on';
select throws_ok($$
    delete from public.perfiles where id = tests.empleado_a()
$$, '23503', null, 'en mantenimiento, la FK del ledger sigue protegiendo');
set local app.mantenimiento_perfiles = '';

-- --- Desactivar corta el acceso de inmediato -------------------------------
update public.perfiles set activo = false where id = tests.empleado_a();

select tests.como(tests.empleado_a());
select is((select count(*) from public.insumos), 0::bigint,
    'usuario desactivado no ve nada (helpers filtran por activo)');
select is((select count(*) from public.tenants), 0::bigint,
    'usuario desactivado no ve ni su tenant');

-- --- perfiles.email es inmutable (hueco v1, cerrado) ------------------------
-- Para el cliente: la columna ni siquiera tiene grant de UPDATE.
select tests.como(tests.admin_a());
select throws_ok($$
    update public.perfiles set email = 'desincronizado@test.local'
    where id = tests.empleado_a()
$$, '42501', null, 'el admin ya no puede desincronizar perfiles.email (grant por columna)');

-- Y para cualquier otro camino (owner incluido): el trigger lo bloquea.
select tests.como_postgres();
select throws_matching($$
    update public.perfiles set email = 'desincronizado@test.local'
    where id = tests.empleado_a()
$$, 'perfil_email_inmutable', 'ni el owner cambia email (el correo vive en Auth)');

-- --- Un empleado siempre tiene área ----------------------------------------
select tests.como(tests.admin_a());
select throws_ok($$
    insert into public.perfiles (id, id_tenant, email, nombre_completo, rol, id_area)
    values (tests.sin_perfil_a(), tests.tenant_a(), 'zz-sin-perfil@test.local',
            'ZZ Sin Área', 'empleado', null)
$$, '23514', null, 'empleado sin área rechazado (CHECK empleado_con_area)');

select * from finish();
rollback;
