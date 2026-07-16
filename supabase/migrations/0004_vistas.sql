-- =====================================================================
-- 0004_vistas.sql  —  Vistas de consulta
-- security_invoker = true: la vista respeta las políticas RLS de las
-- tablas subyacentes (el que consulta solo ve su tenant).
-- =====================================================================

-- PostgREST no puede comparar columna contra columna (stock <= stock_minimo),
-- por eso las alertas de stock bajo viven en una vista.
create view public.insumos_bajo_stock
with (security_invoker = true) as
    select i.*,
           p.nombre as proveedor_nombre
      from public.insumos i
      left join public.proveedores p on p.id = i.id_proveedor
     where i.activo
       and i.stock <= i.stock_minimo;

grant select on public.insumos_bajo_stock to authenticated;
