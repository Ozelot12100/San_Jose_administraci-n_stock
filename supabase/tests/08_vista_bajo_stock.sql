-- =====================================================================
-- 08_vista_bajo_stock.sql — Alertas de stock bajo.
-- La vista insumos_bajo_stock (security_invoker) muestra los insumos
-- activos con stock <= stock_minimo, con el nombre del proveedor, y
-- respeta el aislamiento por tenant.
-- =====================================================================
begin;
set local search_path = public, extensions;
select plan(6);

select tests.fixture_base();

select tests.como(tests.admin_a());

-- jeringas: stock 8 <= mínimo 20 -> debe salir.
select is((select count(*) from public.insumos_bajo_stock where id = tests.insumo_jeringas()),
    1::bigint, 'insumo bajo mínimo aparece en la vista');

-- gasas: stock 120 > mínimo 30 -> no debe salir.
select is((select count(*) from public.insumos_bajo_stock where id = tests.insumo_gasas()),
    0::bigint, 'insumo holgado no aparece');

-- El join trae el nombre del proveedor.
select is((select proveedor_nombre from public.insumos_bajo_stock where id = tests.insumo_jeringas()),
    'ZZ Proveedor Test', 'la vista incluye el nombre del proveedor');

-- Un insumo desactivado deja de alertar aunque siga bajo mínimo.
update public.insumos set activo = false where id = tests.insumo_jeringas();
select is((select count(*) from public.insumos_bajo_stock where id = tests.insumo_jeringas()),
    0::bigint, 'insumo inactivo no alerta');

-- --- Aislamiento: cada tenant ve solo sus alertas --------------------------
select tests.como(tests.admin_b());

select is((select count(*) from public.insumos_bajo_stock where tenant_id = tests.tenant_a()),
    0::bigint, 'B no ve alertas de A');

-- insumo_b: stock 2 <= mínimo 5 -> B sí ve su propia alerta.
select is((select count(*) from public.insumos_bajo_stock where id = tests.insumo_b()),
    1::bigint, 'B ve sus propias alertas');

select * from finish();
rollback;
