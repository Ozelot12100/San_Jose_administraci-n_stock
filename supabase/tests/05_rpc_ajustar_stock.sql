-- =====================================================================
-- 05_rpc_ajustar_stock.sql — Ajustes por conteo físico.
-- Reglas: solo administradores; el ajuste fija stock absoluto y deja
-- movimiento 'ajuste' con |delta|; sin cambio o negativo se rechazan.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(8);

select tests.fixture_base();

-- --- Admin ajusta gasas 120 -> 100 --------------------------------------
select tests.como(tests.admin_a());

select lives_ok($$
    select public.ajustar_stock(
        tests.insumo_gasas(), tests.area_almacen(), 100, 'conteo físico')
$$, 'admin ajusta stock por conteo físico');

select is((select stock from public.insumos where id = tests.insumo_gasas()), 100,
    'el ajuste fija el stock absoluto (120 -> 100)');

select is((select count(*) from public.movimientos
            where id_insumo = tests.insumo_gasas() and tipo = 'ajuste' and cantidad = 20), 1::bigint,
    'el ajuste queda en el ledger con |delta| = 20');

-- --- Validaciones --------------------------------------------------------
select throws_matching($$
    select public.ajustar_stock(tests.insumo_gasas(), tests.area_almacen(), 100, null)
$$, 'sin_cambio', 'ajuste sin cambio rechazado (el stock ya es 100)');

select throws_matching($$
    select public.ajustar_stock(tests.insumo_gasas(), tests.area_almacen(), -1, null)
$$, 'stock_invalido', 'stock negativo rechazado');

select throws_matching($$
    select public.ajustar_stock(tests.insumo_b(), tests.area_almacen(), 10, null)
$$, 'insumo_inexistente', 'insumo de otro tenant rechazado');

-- --- Solo administradores ------------------------------------------------
select tests.como(tests.empleado_a());
select throws_matching($$
    select public.ajustar_stock(tests.insumo_guantes(), tests.area_almacen(), 999, null)
$$, 'no_autorizado', 'empleado no puede ajustar stock');

-- --- BUG CONOCIDO (characterization; la Fase 2 lo arregla) ---------------
-- La RPC anexa " [ajuste X -> Y]" a las observaciones. Con observaciones
-- cercanas al límite de 300, el sufijo empuja el total por encima del CHECK
-- y revienta con check_violation (23514) en vez de un error de dominio.
-- Cuando la Fase 2 mueva la trazabilidad a id_movimiento_ajustado, este
-- caso debe pasar a lives_ok.
select tests.como(tests.admin_a());
select throws_ok($$
    select public.ajustar_stock(
        tests.insumo_gasas(), tests.area_almacen(), 90, repeat('x', 295))
$$, '23514', null,
    'BUG conocido: observaciones al límite revientan por el sufijo [ajuste]');

select * from finish();
rollback;
