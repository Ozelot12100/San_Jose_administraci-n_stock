-- =====================================================================
-- 0005_stock_solo_via_rpc.sql
--
-- Cierra un agujero real: `insumos.stock` era escribible directamente.
--
-- La política insumos_write_admin es `for all`, así que cualquier admin podía
-- hacer PATCH /rest/v1/insumos?id=eq.X {"stock": 9999} y dejar el stock sin un
-- solo movimiento que lo explicara. Verificado con una petición real: 12 -> 9999,
-- cero movimientos. El ledger inmutable no servía de nada si el saldo que
-- describe se puede cambiar por otro lado.
--
-- Importa porque es exactamente la amenaza que un inventario clínico debe
-- cubrir: que alguien saque material y borre el rastro. `ajustar_stock` ya
-- existe para corregir conteos y SÍ deja constancia; lo que faltaba era impedir
-- el atajo.
--
-- Es el mismo razonamiento que 0002 ya aplicaba a `movimientos` (revocar la
-- escritura directa aunque las políticas RLS parezcan suficientes), solo que
-- aquí hace falta a nivel de COLUMNA.
--
-- En Postgres un GRANT de tabla cubre todas las columnas, así que no basta con
-- revocar la columna: hay que revocar la tabla y volver a otorgar columna por
-- columna. Las RPC no se ven afectadas: son SECURITY DEFINER y corren como
-- owner, saltándose estos permisos.
-- =====================================================================

revoke insert, update on public.insumos from authenticated;

-- Alta: todo menos `stock`, que arranca en 0 (default de la tabla). Si el alta
-- trae stock inicial, la app registra una entrada por la RPC y así queda en el
-- historial de dónde salió ese material.
grant insert (
    tenant_id, nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo
) on public.insumos to authenticated;

-- Edición: datos del catálogo. `stock` NO está en la lista a propósito.
grant update (
    nombre, descripcion, unidad,
    stock_minimo, id_proveedor, activo, actualizado_en
) on public.insumos to authenticated;
