-- =====================================================================
-- 05_rpc_ajustar_stock.sql — Ajustes por conteo físico.
-- Reglas: solo administradores; el ajuste fija stock absoluto y deja
-- movimiento 'ajuste' con |delta|; sin cambio o negativo se rechazan.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(12);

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

-- --- Observaciones al límite del CHECK (bug v1, arreglado) ---------------
-- v1 anexaba " [ajuste X -> Y]" al texto y reventaba el CHECK de 300 con
-- observaciones largas. La trazabilidad ahora es estructural
-- (id_movimiento_ajustado), así que el texto del usuario entra intacto.
select tests.como(tests.admin_a());
select lives_ok($$
    select public.ajustar_stock(
        tests.insumo_gasas(), tests.area_almacen(), 90, repeat('x', 295))
$$, 'observaciones de 295 caracteres ya no revientan (sin sufijo)');

select is((select stock from public.insumos where id = tests.insumo_gasas()), 90,
    'el ajuste con observaciones largas se aplicó (100 -> 90)');

-- --- Trazabilidad estructural: ajuste que referencia al original ----------
-- Corrige el primer ajuste (el de 120 -> 100) apuntándolo con
-- p_movimiento_original; la columna id_movimiento_ajustado debe quedar
-- poblada.
create temp table _mov_original as
    select id from public.movimientos
     where id_insumo = tests.insumo_gasas() and tipo = 'ajuste'
     order by fecha_utc limit 1;

select lives_ok($$
    select public.ajustar_stock(
        tests.insumo_gasas(), tests.area_almacen(), 95,
        'corrección del conteo anterior', (select id from _mov_original))
$$, 'ajuste con referencia al movimiento original');

select is((select count(*) from public.movimientos
            where id_movimiento_ajustado = (select id from _mov_original)), 1::bigint,
    'id_movimiento_ajustado quedó poblado (trazabilidad ajuste -> original)');

-- La referencia debe ser del MISMO insumo (y tenant).
select throws_matching($$
    select public.ajustar_stock(
        tests.insumo_jeringas(), tests.area_almacen(), 5,
        null, (select id from _mov_original))
$$, 'movimiento_original_invalido',
    'referencia a un movimiento de otro insumo rechazada');

select * from finish();
rollback;
