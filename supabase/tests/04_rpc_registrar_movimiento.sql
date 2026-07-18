-- =====================================================================
-- 04_rpc_registrar_movimiento.sql — La RPC de entradas/salidas.
-- Reglas de negocio: stock nunca negativo; empleado solo en su área,
-- admin en cualquiera; cada cambio de stock deja movimiento; las
-- validaciones de dominio rechazan basura sin efectos colaterales.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(19);

select tests.fixture_base();

-- --- Empleado: salida atómica en su área (guantes 40 -> 35) -----------
select tests.como(tests.empleado_a());

select lives_ok($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'salida', 5, tests.area_almacen(), 'prueba salida')
$$, 'empleado registra salida en su área');

select is((select stock from public.insumos where id = tests.insumo_guantes()), 35,
    'la salida descuenta stock (40 -> 35)');

select is((select count(*) from public.movimientos
            where id_insumo = tests.insumo_guantes() and tipo = 'salida' and cantidad = 5), 1::bigint,
    'la salida queda en el ledger');

-- --- Empleado: entrada en su área (35 -> 45) ---------------------------
select lives_ok($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 10, tests.area_almacen(), 'prueba entrada')
$$, 'empleado registra entrada en su área');

select is((select stock from public.insumos where id = tests.insumo_guantes()), 45,
    'la entrada suma stock (35 -> 45)');

-- --- Stock insuficiente: rechazo SIN efectos ---------------------------
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_jeringas(), 'salida', 999, tests.area_almacen(), null)
$$, 'stock_insuficiente', 'salida imposible rechazada (stock nunca negativo)');

select is((select stock from public.insumos where id = tests.insumo_jeringas()), 8,
    'el stock no cambió pese al rechazo');

select is((select count(*) from public.movimientos where id_insumo = tests.insumo_jeringas()), 0::bigint,
    'el rechazo no dejó movimiento fantasma');

-- --- Empleado fuera de su área: denegado -------------------------------
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 1, tests.area_urgencias(), null)
$$, 'area_no_autorizada', 'empleado no registra fuera de su área');

-- --- Validaciones de dominio -------------------------------------------
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'salida', 0, tests.area_almacen(), null)
$$, 'cantidad_invalida', 'cantidad 0 rechazada');

select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'salida', -5, tests.area_almacen(), null)
$$, 'cantidad_invalida', 'cantidad negativa rechazada');

-- Tope de sanidad (0004): un typo con dígitos de más no entra al ledger.
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 1000001, tests.area_almacen(), null)
$$, 'movimientos_cantidad_max', 'cantidad de más de un millón rechazada (typo de dígitos)');

select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'ajuste', 1, tests.area_almacen(), null)
$$, 'tipo_invalido', 'tipo ajuste rechazado (para eso está ajustar_stock)');

select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 1, tests.area_b(), null)
$$, 'area_invalida', 'área de otro tenant rechazada');

select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_b(), 'entrada', 1, tests.area_almacen(), null)
$$, 'insumo_inexistente', 'insumo de otro tenant rechazado');

-- --- Admin: sin restricción de área (jeringas 8 -> 20 en Urgencias) ----
select tests.como(tests.admin_a());

select lives_ok($$
    select public.registrar_movimiento(
        tests.insumo_jeringas(), 'entrada', 12, tests.area_urgencias(), 'compra urgencias')
$$, 'admin registra en cualquier área del tenant');

select is((select stock from public.insumos where id = tests.insumo_jeringas()), 20,
    'entrada del admin aplicada (8 -> 20)');

-- --- Cuenta Auth sin perfil: denegado -----------------------------------
select tests.como(tests.sin_perfil_a());
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 1, tests.area_almacen(), null)
$$, 'sin_perfil', 'cuenta Auth sin perfil no registra movimientos');

-- --- Usuario desactivado: denegado --------------------------------------
select tests.como_postgres();
update public.perfiles set activo = false where id = tests.empleado_a();
select tests.como(tests.empleado_a());
select throws_matching($$
    select public.registrar_movimiento(
        tests.insumo_guantes(), 'entrada', 1, tests.area_almacen(), null)
$$, 'usuario_inactivo', 'usuario desactivado no registra movimientos');

select * from finish();
rollback;
