-- =====================================================================
-- 06_ledger_inmutable.sql — El historial no se toca, ni el saldo tampoco.
-- Reglas: movimientos es un ledger inmutable (sin INSERT/UPDATE/DELETE
-- directo, ni siquiera para administradores) y el saldo insumos.stock
-- SOLO se mueve vía RPC (grants por columna de 0005). El resto del
-- catálogo sigue siendo editable.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(9);

select tests.fixture_base();

-- Un movimiento real para intentar mutarlo después.
select tests.como(tests.admin_a());
select public.registrar_movimiento(
    tests.insumo_guantes(), 'entrada', 5, tests.area_almacen(), 'fixture ledger');

-- --- Ni el ADMIN muta el ledger ------------------------------------------
select throws_ok($$
    update public.movimientos set cantidad = 999
$$, '42501', null, 'ni el admin edita movimientos');

select throws_ok($$
    delete from public.movimientos
$$, '42501', null, 'ni el admin borra movimientos');

select throws_ok($$
    insert into public.movimientos (id_tenant, tipo, cantidad, id_insumo, id_usuario, id_area)
    values (tests.tenant_a(), 'entrada', 1, tests.insumo_guantes(),
            tests.admin_a(), tests.area_almacen())
$$, '42501', null, 'ni el admin inserta movimientos a mano');

-- --- El saldo no se toca por fuera de la RPC -------------------------------
select throws_ok($$
    update public.insumos set stock = 9999 where id = tests.insumo_guantes()
$$, '42501', null, 'ni el admin escribe insumos.stock directamente');

select throws_ok($$
    insert into public.insumos (id_tenant, nombre, stock)
    values (tests.tenant_a(), 'ZZ Colado con stock', 999)
$$, '42501', null, 'el alta de insumo no puede traer stock (entra por RPC)');

select is((select stock from public.insumos where id = tests.insumo_guantes()), 45,
    'el stock sigue siendo el que dejó la RPC (40 + 5)');

-- --- Pero el catálogo SÍ es editable ---------------------------------------
select lives_ok($$
    update public.insumos set stock_minimo = 7 where id = tests.insumo_guantes()
$$, 'el resto del catálogo sigue editable (stock_minimo)');

-- --- El empleado, con más razón, tampoco muta el ledger --------------------
select tests.como(tests.empleado_a());

select throws_ok($$
    update public.movimientos set cantidad = 999
$$, '42501', null, 'el empleado no edita movimientos');

select throws_ok($$
    delete from public.movimientos
$$, '42501', null, 'el empleado no borra movimientos');

select * from finish();
rollback;
