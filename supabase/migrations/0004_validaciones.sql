-- =====================================================================
-- 0004_validaciones.sql — Topes de longitud y de magnitud.
--
-- El baseline (0001-0003) capaba descripcion/direccion/observaciones pero
-- dejó sin tope los nombres, la unidad, el teléfono y las cantidades: un
-- nombre de 10,000 caracteres o una cantidad de 2,000,000,000 eran datos
-- "válidos". La UI valida primero (con límites más estrictos); estos CHECK
-- son la red de la BD contra clientes viejos o llamadas directas a la API.
--
-- Los topes son GENEROSOS a propósito: más holgados que los de la UI para
-- que el import legacy (Migracion/import_legacy.sql, que inserta directo)
-- no choque con datos históricos largos.
-- =====================================================================

-- Nombres de catálogo: suficiente para cualquier nombre real de insumo,
-- área, proveedor o persona; corta el abuso por kilobytes.
alter table public.tenants
    add constraint tenants_nombre_max
        check (length(nombre) <= 150);

alter table public.areas
    add constraint areas_nombre_max
        check (length(nombre) <= 100);

alter table public.proveedores
    add constraint proveedores_nombre_max
        check (length(nombre) <= 150),
    add constraint proveedores_telefono_max
        check (telefono is null or length(telefono) <= 30);

alter table public.perfiles
    add constraint perfiles_nombre_max
        check (length(nombre_completo) <= 150);

alter table public.insumos
    add constraint insumos_nombre_max
        check (length(nombre) <= 150),
    add constraint insumos_unidad_max
        check (unidad is null or length(unidad) <= 30),
    -- El punto de reorden de una clínica jamás es de millones.
    add constraint insumos_stock_minimo_max
        check (stock_minimo <= 1000000);

-- Tope de sanidad del ledger: ningún movimiento legítimo de una clínica
-- mueve un millón de piezas de golpe. Un typo con dígitos de más se
-- rechaza aquí aunque el cliente no valide (el saldo acumulado en
-- insumos.stock NO se capa: crece legítimamente con el tiempo).
alter table public.movimientos
    add constraint movimientos_cantidad_max
        check (cantidad <= 1000000);
