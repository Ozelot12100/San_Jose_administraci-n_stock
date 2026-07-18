-- =====================================================================
-- verificacion.sql — Suite de verificación de la capa de datos.
-- Se ejecuta contra el stack local:
--   docker exec -i <db-container> psql -U postgres -d postgres \
--     -v ON_ERROR_STOP=1 -f - < supabase/tests/verificacion.sql
-- Todo corre dentro de una transacción que se revierte al final:
-- no deja rastro. Cualquier fallo aborta con código != 0.
-- =====================================================================
\set ON_ERROR_STOP on
begin;

-- ---------------------------------------------------------------------
-- 0. Fixtures: segundo tenant con su propio admin, para probar aislamiento
-- ---------------------------------------------------------------------
insert into public.tenants (id, nombre, slug)
values ('99999999-9999-9999-9999-999999999999', 'Clínica Rival', 'rival');

insert into auth.users (instance_id, id, aud, role, email, encrypted_password,
                        email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '99999999-9999-9999-9999-999999999901',
        'authenticated', 'authenticated', 'admin@rival.local',
        extensions.crypt('Rival123!', extensions.gen_salt('bf')),
        now(), '{"provider":"email","providers":["email"]}', '{}', now(), now());

insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area, activo)
values ('99999999-9999-9999-9999-999999999901', '99999999-9999-9999-9999-999999999999',
        'admin@rival.local', 'Admin Rival', 'administrador', null, true);

-- Identidades del seed (tenant San José)
-- admin:    44444444-4444-4444-4444-444444444401  (rol administrador, sin área)
-- empleado: 44444444-4444-4444-4444-444444444402  (rol empleado, área Almacén ...201)
--
-- Los checks NO dan por buenas cantidades concretas del seed: comparan contra
-- lo que hay en la tabla. El seed es demo y cambia; la regla que se verifica
-- (cada quien ve su tenant y nada más) no.

-- Insumos propios de la suite, con cantidades conocidas. Antes los checks
-- usaban los del seed, y bastó con enriquecer el seed demo para que toda la
-- suite reventara: los tests tienen que traer sus fixtures.
insert into public.insumos (id, tenant_id, nombre, unidad, stock, stock_minimo)
values
    ('55555555-5555-5555-5555-555555555501', '11111111-1111-1111-1111-111111111111',
     'ZZ Test Guantes',  'caja',    40,  10),
    ('55555555-5555-5555-5555-555555555502', '11111111-1111-1111-1111-111111111111',
     'ZZ Test Jeringas', 'unidad',   8,  20),
    ('55555555-5555-5555-5555-555555555503', '11111111-1111-1111-1111-111111111111',
     'ZZ Test Gasas',    'paquete', 120, 30);

-- Se anota ahora, como postgres (sin RLS de por medio), cuántos insumos tiene
-- de verdad San José. Después los checks comparan contra esto en vez de contra
-- un número escrito a mano que se rompe cada vez que cambia el seed.
create temp table _esperado as
select count(*)::int as insumos_sanjose
  from public.insumos
 where tenant_id = '11111111-1111-1111-1111-111111111111' and activo;

-- La crea postgres, pero los checks corren como authenticated.
grant select on _esperado to authenticated;

-- ---------------------------------------------------------------------
-- 1. RLS: el admin del tenant rival NO ve nada de San José
-- ---------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims to '{"sub":"99999999-9999-9999-9999-999999999901","role":"authenticated"}';

do $$
begin
    if (select count(*) from public.insumos) <> 0 then
        raise exception 'FALLO aislamiento: tenant rival ve % insumos de San José',
            (select count(*) from public.insumos);
    end if;
    if (select count(*) from public.perfiles) <> 1 then
        raise exception 'FALLO aislamiento: tenant rival ve perfiles ajenos';
    end if;
    if (select count(*) from public.movimientos) <> 0 then
        raise exception 'FALLO aislamiento: tenant rival ve movimientos ajenos';
    end if;
    raise notice 'OK 1: aislamiento multi-tenant';
end $$;

-- ---------------------------------------------------------------------
-- 2. RLS: el empleado de San José VE los datos de su tenant
-- ---------------------------------------------------------------------
set local request.jwt.claims to '{"sub":"44444444-4444-4444-4444-444444444402","role":"authenticated"}';

do $$
declare
    v_ve      integer;
    v_totales integer;
begin
    select count(*) into v_ve from public.insumos where activo;
    select insumos_sanjose into v_totales from _esperado;

    if v_ve <> v_totales or v_ve = 0 then
        raise exception 'FALLO: el empleado ve % insumos y su tenant tiene %',
            v_ve, v_totales;
    end if;
    raise notice 'OK 2: empleado ve su tenant (% insumos)', v_ve;
end $$;

-- ---------------------------------------------------------------------
-- 3. RLS: el empleado NO puede escribir catálogos (solo admin)
-- ---------------------------------------------------------------------
do $$
declare v_filas integer;
begin
    insert into public.insumos (tenant_id, nombre)
    values ('11111111-1111-1111-1111-111111111111', 'Hackeo del empleado');
    get diagnostics v_filas = row_count;
    raise exception 'FALLO: empleado pudo insertar insumo';
exception
    when insufficient_privilege or check_violation then
        raise notice 'OK 3: empleado no escribe catálogos (%)', sqlerrm;
    when others then
        if sqlerrm like '%row-level security%' then
            raise notice 'OK 3: empleado no escribe catálogos (RLS)';
        else
            raise;
        end if;
end $$;

-- ---------------------------------------------------------------------
-- 4. RPC: empleado registra SALIDA en su área; stock baja atómicamente
-- ---------------------------------------------------------------------
do $$
declare
    v_mov public.movimientos;
    v_stock integer;
begin
    v_mov := public.registrar_movimiento(
        '55555555-5555-5555-5555-555555555501', 'salida', 5,
        '22222222-2222-2222-2222-222222222201', 'prueba salida');
    select stock into v_stock from public.insumos
     where id = '55555555-5555-5555-5555-555555555501';
    if v_stock <> 35 then
        raise exception 'FALLO: stock esperado 35, hay %', v_stock;
    end if;
    if v_mov.tipo <> 'salida' or v_mov.cantidad <> 5 then
        raise exception 'FALLO: movimiento mal registrado';
    end if;
    raise notice 'OK 4: salida atómica (40 -> 35)';
end $$;

-- ---------------------------------------------------------------------
-- 5. RPC: salida con stock insuficiente FALLA y no cambia nada
-- ---------------------------------------------------------------------
do $$
declare v_stock integer;
begin
    begin
        perform public.registrar_movimiento(
            '55555555-5555-5555-5555-555555555502', 'salida', 999,
            '22222222-2222-2222-2222-222222222201', null);
        raise exception 'FALLO: salida imposible fue aceptada';
    exception when others then
        if sqlerrm not like '%stock_insuficiente%' then raise; end if;
    end;
    select stock into v_stock from public.insumos
     where id = '55555555-5555-5555-5555-555555555502';
    if v_stock <> 8 then
        raise exception 'FALLO: stock cambió pese al rechazo (%)', v_stock;
    end if;
    raise notice 'OK 5: stock insuficiente rechazado sin efectos';
end $$;

-- ---------------------------------------------------------------------
-- 6. RPC: empleado NO puede registrar en área ajena (Urgencias)
-- ---------------------------------------------------------------------
do $$
begin
    begin
        perform public.registrar_movimiento(
            '55555555-5555-5555-5555-555555555501', 'entrada', 1,
            '22222222-2222-2222-2222-222222222202', null);
        raise exception 'FALLO: empleado registró fuera de su área';
    exception when others then
        if sqlerrm not like '%area_no_autorizada%' then raise; end if;
    end;
    raise notice 'OK 6: empleado limitado a su área';
end $$;

-- ---------------------------------------------------------------------
-- 7. Ledger inmutable: UPDATE/DELETE directo sobre movimientos denegado
-- ---------------------------------------------------------------------
do $$
begin
    begin
        update public.movimientos set cantidad = 999;
        raise exception 'FALLO: UPDATE directo de movimientos permitido';
    exception when insufficient_privilege then null;
    end;
    begin
        delete from public.movimientos;
        raise exception 'FALLO: DELETE directo de movimientos permitido';
    exception when insufficient_privilege then null;
    end;
    begin
        insert into public.movimientos (tenant_id, tipo, cantidad, id_insumo, id_usuario, id_area)
        values ('11111111-1111-1111-1111-111111111111', 'entrada', 1,
                '55555555-5555-5555-5555-555555555501',
                '44444444-4444-4444-4444-444444444402',
                '22222222-2222-2222-2222-222222222201');
        raise exception 'FALLO: INSERT directo de movimientos permitido';
    exception when insufficient_privilege then null;
    end;
    raise notice 'OK 7: ledger inmutable (escritura solo vía RPC)';
end $$;

-- ---------------------------------------------------------------------
-- 8. RPC admin: entrada en cualquier área + ajuste de stock
-- ---------------------------------------------------------------------
set local request.jwt.claims to '{"sub":"44444444-4444-4444-4444-444444444401","role":"authenticated"}';

do $$
declare v_stock integer; v_mov public.movimientos;
begin
    -- admin registra entrada en Urgencias (no es su área: no tiene)
    perform public.registrar_movimiento(
        '55555555-5555-5555-5555-555555555502', 'entrada', 12,
        '22222222-2222-2222-2222-222222222202', 'compra urgencias');
    select stock into v_stock from public.insumos
     where id = '55555555-5555-5555-5555-555555555502';
    if v_stock <> 20 then
        raise exception 'FALLO: entrada admin, stock esperado 20, hay %', v_stock;
    end if;

    -- ajuste por conteo físico a 100
    v_mov := public.ajustar_stock(
        '55555555-5555-5555-5555-555555555503',
        '22222222-2222-2222-2222-222222222201', 100, 'conteo físico');
    select stock into v_stock from public.insumos
     where id = '55555555-5555-5555-5555-555555555503';
    if v_stock <> 100 or v_mov.tipo <> 'ajuste' or v_mov.cantidad <> 20 then
        raise exception 'FALLO: ajuste mal aplicado (stock %, tipo %, cant %)',
            v_stock, v_mov.tipo, v_mov.cantidad;
    end if;
    raise notice 'OK 8: admin sin restricción de área + ajuste correcto';
end $$;

-- ---------------------------------------------------------------------
-- 9. ajustar_stock denegado a empleados
-- ---------------------------------------------------------------------
set local request.jwt.claims to '{"sub":"44444444-4444-4444-4444-444444444402","role":"authenticated"}';
do $$
begin
    begin
        perform public.ajustar_stock(
            '55555555-5555-5555-5555-555555555501',
            '22222222-2222-2222-2222-222222222201', 999, null);
        raise exception 'FALLO: empleado pudo ajustar stock';
    exception when others then
        if sqlerrm not like '%no_autorizado%' then raise; end if;
    end;
    raise notice 'OK 9: ajuste solo para administradores';
end $$;

-- ---------------------------------------------------------------------
-- 10. Usuario desactivado pierde todo acceso (helpers filtran por activo)
-- ---------------------------------------------------------------------
reset role;
update public.perfiles set activo = false
 where id = '44444444-4444-4444-4444-444444444402';

set local role authenticated;
set local request.jwt.claims to '{"sub":"44444444-4444-4444-4444-444444444402","role":"authenticated"}';
do $$
begin
    if (select count(*) from public.insumos) <> 0 then
        raise exception 'FALLO: usuario desactivado sigue viendo datos';
    end if;
    begin
        perform public.registrar_movimiento(
            '55555555-5555-5555-5555-555555555501', 'entrada', 1,
            '22222222-2222-2222-2222-222222222201', null);
        raise exception 'FALLO: usuario desactivado pudo registrar movimiento';
    exception when others then
        if sqlerrm not like '%usuario_inactivo%' and sqlerrm not like '%sin_perfil%' then raise; end if;
    end;
    raise notice 'OK 10: desactivar usuario corta el acceso de inmediato';
end $$;

-- ---------------------------------------------------------------------
-- 11. Vista insumos_bajo_stock respeta RLS y compara stock vs mínimo
-- ---------------------------------------------------------------------
set local request.jwt.claims to '{"sub":"44444444-4444-4444-4444-444444444401","role":"authenticated"}';
do $$
declare
    v_sale_bajo boolean;
    v_sale_alto boolean;
begin
    -- Se comprueba la regla sobre las fixtures propias, no el total de la vista:
    -- el seed demo tiene sus propios insumos bajo mínimo y el número cambia.
    -- Tras los pasos previos: jeringas stock 20, mínimo 20 -> bajo stock (<=).
    -- Gasas quedan holgadas -> no deben salir.
    select exists (select 1 from public.insumos_bajo_stock
                    where id = '55555555-5555-5555-5555-555555555502')
      into v_sale_bajo;
    select exists (select 1 from public.insumos_bajo_stock
                    where id = '55555555-5555-5555-5555-555555555503')
      into v_sale_alto;

    if not v_sale_bajo then
        raise exception 'FALLO: jeringas (20 <= mínimo 20) no salen en bajo stock';
    end if;
    if v_sale_alto then
        raise exception 'FALLO: gasas con stock holgado salen en bajo stock';
    end if;

    -- Y la vista tiene que seguir filtrando por tenant.
    if exists (select 1 from public.insumos_bajo_stock
                where tenant_id <> '11111111-1111-1111-1111-111111111111') then
        raise exception 'FALLO: la vista bajo stock filtra insumos de otro tenant';
    end if;
    raise notice 'OK 11: vista bajo stock correcta y con RLS';
end $$;

-- ---------------------------------------------------------------------
-- 12. El saldo no se puede tocar por fuera del historial.
--
-- Sin esto (0005), un admin podía PATCH /insumos {"stock": 9999} por PostgREST
-- y dejar el stock sin ningún movimiento que lo explicara: el ledger inmutable
-- no valía de nada si el saldo que describe se cambia por otro lado. Es la
-- amenaza que un inventario clínico tiene que cubrir (sacar material y borrar
-- el rastro), así que se verifica que siga cerrado.
-- ---------------------------------------------------------------------
do $$
declare v_stock integer;
begin
    perform set_config('request.jwt.claims',
        '{"sub":"44444444-4444-4444-4444-444444444401","role":"authenticated"}', true);
    set local role authenticated;

    select stock into v_stock from public.insumos
     where id = '55555555-5555-5555-5555-555555555501';

    begin
        update public.insumos set stock = 9999
         where id = '55555555-5555-5555-5555-555555555501';
        raise exception 'FALLO: un admin pudo escribir insumos.stock directamente';
    exception when insufficient_privilege then null;
    end;

    -- Y el resto del catálogo tiene que seguir siendo editable.
    update public.insumos set stock_minimo = 7
     where id = '55555555-5555-5555-5555-555555555501';

    if (select stock from public.insumos
         where id = '55555555-5555-5555-5555-555555555501') <> v_stock then
        raise exception 'FALLO: el stock cambió sin pasar por la RPC';
    end if;

    reset role;
    raise notice 'OK 12: stock solo se mueve vía RPC; el catálogo sigue editable';
end $$;

rollback;
\echo '=== VERIFICACION COMPLETA: todos los checks OK (transaccion revertida) ==='
