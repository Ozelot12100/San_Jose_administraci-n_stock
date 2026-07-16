-- =====================================================================
-- seed.sql  —  Datos demo para desarrollo local (supabase db reset).
--
-- Inventario clínico INVENTADO pero realista: catálogos, cuatro usuarios y
-- ~3 meses de historial de movimientos. Sirve para probar la app con datos
-- de verdad (reportes con rangos de fecha, alertas de stock bajo, el rol
-- empleado atado a su área).
--
-- El historial se genera con aritmética determinista, NO con random(): así
-- dos `db reset` producen exactamente los mismos datos y las capturas de
-- pantalla y los reportes se pueden comparar entre ejecuciones.
--
-- NO usar en producción: allí el tenant y el admin se crean con el runbook.
-- Contraseñas demo, solo local.
-- =====================================================================

do $$
declare
    v_tenant   uuid := '11111111-1111-1111-1111-111111111111';
    v_area_alm uuid := '22222222-2222-2222-2222-222222222201';
    v_area_urg uuid := '22222222-2222-2222-2222-222222222202';
    v_area_con uuid := '22222222-2222-2222-2222-222222222203';
    v_area_qui uuid := '22222222-2222-2222-2222-222222222204';
    v_area_lab uuid := '22222222-2222-2222-2222-222222222205';
    v_prov1    uuid := '33333333-3333-3333-3333-333333333301';
    v_prov2    uuid := '33333333-3333-3333-3333-333333333302';
    v_prov3    uuid := '33333333-3333-3333-3333-333333333303';
    v_prov4    uuid := '33333333-3333-3333-3333-333333333304';
    v_admin    uuid := '44444444-4444-4444-4444-444444444401';
    v_emple    uuid := '44444444-4444-4444-4444-444444444402';
    v_enfer    uuid := '44444444-4444-4444-4444-444444444403';
    v_baja     uuid := '44444444-4444-4444-4444-444444444404';
begin
    insert into public.tenants (id, nombre, slug)
    values (v_tenant, 'Clínica San José', 'san-jose')
    on conflict (id) do nothing;

    insert into public.areas (id, tenant_id, nombre) values
        (v_area_alm, v_tenant, 'Almacén'),
        (v_area_urg, v_tenant, 'Urgencias'),
        (v_area_con, v_tenant, 'Consulta Externa'),
        (v_area_qui, v_tenant, 'Quirófano'),
        (v_area_lab, v_tenant, 'Laboratorio')
    on conflict (id) do nothing;

    insert into public.proveedores (id, tenant_id, nombre, telefono, direccion) values
        (v_prov1, v_tenant, 'Distribuidora Médica del Norte', '555-0100', 'Av. Salud 123, Col. Centro'),
        (v_prov2, v_tenant, 'Insumos Hospitalarios GAMA',     '555-0142', 'Calle Pino 45, Parque Industrial'),
        (v_prov3, v_tenant, 'Farmacéutica Vida S.A.',         '555-0177', 'Blvd. Reforma 890'),
        (v_prov4, v_tenant, 'Laboratorios Ruiz',              '555-0233', 'Av. Hidalgo 12')
    on conflict (id) do nothing;

    -- Insumos. El stock se recalcula abajo a partir del historial: lo que se
    -- pone aquí es solo el punto de partida.
    insert into public.insumos (tenant_id, nombre, descripcion, unidad, stock, stock_minimo, id_proveedor) values
        (v_tenant, 'Guantes de nitrilo M',        'Caja con 100 piezas',        'caja',     0, 0, v_prov1),
        (v_tenant, 'Guantes de nitrilo L',        'Caja con 100 piezas',        'caja',     0, 0, v_prov1),
        (v_tenant, 'Guantes estériles 7.5',       'Par estéril individual',     'par',      0, 0, v_prov1),
        (v_tenant, 'Jeringa 5ml',                 'Estéril desechable',         'unidad',   0, 0, v_prov1),
        (v_tenant, 'Jeringa 10ml',                'Estéril desechable',         'unidad',   0, 0, v_prov1),
        (v_tenant, 'Gasa estéril 10x10',          'Paquete con 10 piezas',      'paquete',  0, 0, v_prov2),
        (v_tenant, 'Venda elástica 10cm',         'Rollo de 5 metros',          'rollo',    0, 0, v_prov2),
        (v_tenant, 'Tela adhesiva 2.5cm',         'Rollo hipoalergénico',       'rollo',    0, 0, v_prov2),
        (v_tenant, 'Torundas de algodón',         'Bolsa con 200 piezas',       'bolsa',    0, 0, v_prov2),
        (v_tenant, 'Abatelenguas de madera',      'Paquete con 500 piezas',     'paquete',  0, 0, v_prov2),
        (v_tenant, 'Cubrebocas triple capa',      'Caja con 50 piezas',         'caja',     0, 0, v_prov2),
        (v_tenant, 'Bata quirúrgica desechable',  'Talla única, estéril',       'unidad',   0, 0, v_prov2),
        (v_tenant, 'Alcohol etílico 70%',         'Botella de 1 litro',         'botella',  0, 0, v_prov3),
        (v_tenant, 'Yodopovidona 120ml',          'Frasco antiséptico',         'frasco',   0, 0, v_prov3),
        (v_tenant, 'Jabón antiséptico 1L',        'Botella con dosificador',    'botella',  0, 0, v_prov3),
        (v_tenant, 'Solución salina 0.9% 500ml',  'Bolsa para infusión',        'bolsa',    0, 0, v_prov3),
        (v_tenant, 'Agua inyectable 10ml',        'Ampolleta',                  'unidad',   0, 0, v_prov3),
        (v_tenant, 'Equipo de venoclisis',        'Normogotero estéril',        'unidad',   0, 0, v_prov1),
        (v_tenant, 'Catéter IV 22G',              'Estéril con aguja',          'unidad',   0, 0, v_prov1),
        (v_tenant, 'Sutura seda 3-0',             'Sobre con aguja curva',      'sobre',    0, 0, v_prov1),
        (v_tenant, 'Tubos de ensayo tapa roja',   'Caja con 100 piezas',        'caja',     0, 0, v_prov4),
        (v_tenant, 'Lancetas para glucometría',   'Caja con 100 piezas',        'caja',     0, 0, v_prov4),
        (v_tenant, 'Papel para electrocardiógrafo','Rollo térmico 50mm',        'rollo',    0, 0, v_prov4),
        (v_tenant, 'Bolsas rojas RPBI',           'Paquete con 25 piezas',      'paquete',  0, 0, v_prov4)
    on conflict (tenant_id, nombre) do nothing;

    -- ------------------------------------------------------------------
    -- Usuarios de Supabase Auth + identidad email.
    -- Los campos *_token y email_change van como '' (no NULL): GoTrue falla
    -- con "Database error querying schema" si encuentra NULL en ellos.
    -- ------------------------------------------------------------------
    insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password,
        email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
        created_at, updated_at,
        confirmation_token, recovery_token,
        email_change, email_change_token_new, email_change_token_current,
        phone_change, phone_change_token, reauthentication_token
    ) values
        ('00000000-0000-0000-0000-000000000000', v_admin, 'authenticated', 'authenticated',
         'admin@sanjose.local', extensions.crypt('Admin123!', extensions.gen_salt('bf')),
         now(), '{"provider":"email","providers":["email"]}', '{"nombre":"Administrador"}', now(), now(),
         '', '', '', '', '', '', '', ''),
        ('00000000-0000-0000-0000-000000000000', v_emple, 'authenticated', 'authenticated',
         'empleado@sanjose.local', extensions.crypt('Empleado123!', extensions.gen_salt('bf')),
         now(), '{"provider":"email","providers":["email"]}', '{"nombre":"Empleado Almacén"}', now(), now(),
         '', '', '', '', '', '', '', ''),
        ('00000000-0000-0000-0000-000000000000', v_enfer, 'authenticated', 'authenticated',
         'enfermera@sanjose.local', extensions.crypt('Empleado123!', extensions.gen_salt('bf')),
         now(), '{"provider":"email","providers":["email"]}', '{"nombre":"Enfermera Urgencias"}', now(), now(),
         '', '', '', '', '', '', '', ''),
        ('00000000-0000-0000-0000-000000000000', v_baja, 'authenticated', 'authenticated',
         'exempleado@sanjose.local', extensions.crypt('Empleado123!', extensions.gen_salt('bf')),
         now(), '{"provider":"email","providers":["email"]}', '{"nombre":"Ex Empleado"}', now(), now(),
         '', '', '', '', '', '', '', '')
    on conflict (id) do nothing;

    insert into auth.identities (
        provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at
    ) values
        (v_admin::text, v_admin, format('{"sub":"%s","email":"admin@sanjose.local"}', v_admin)::jsonb,
         'email', now(), now(), now()),
        (v_emple::text, v_emple, format('{"sub":"%s","email":"empleado@sanjose.local"}', v_emple)::jsonb,
         'email', now(), now(), now()),
        (v_enfer::text, v_enfer, format('{"sub":"%s","email":"enfermera@sanjose.local"}', v_enfer)::jsonb,
         'email', now(), now(), now()),
        (v_baja::text, v_baja, format('{"sub":"%s","email":"exempleado@sanjose.local"}', v_baja)::jsonb,
         'email', now(), now(), now())
    on conflict (provider, provider_id) do nothing;

    -- El ex empleado va inactivo a propósito: sirve para ver en la pantalla de
    -- usuarios cómo se muestra alguien dado de baja (y que ya no puede entrar).
    insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area, activo) values
        (v_admin, v_tenant, 'admin@sanjose.local',      'Administrador San José', 'administrador', null,      true),
        (v_emple, v_tenant, 'empleado@sanjose.local',   'Empleado Almacén',       'empleado',      v_area_alm, true),
        (v_enfer, v_tenant, 'enfermera@sanjose.local',  'Enfermera Urgencias',    'empleado',      v_area_urg, true),
        (v_baja,  v_tenant, 'exempleado@sanjose.local', 'Ex Empleado',            'empleado',      v_area_con, false)
    on conflict (id) do nothing;
end $$;

-- =====================================================================
-- Historial: ~3 meses de entradas y salidas.
--
-- Se inserta directo (no vía RPC) porque el RPC depende de auth.uid(), que
-- aquí es null. A cambio hay que mantener la coherencia a mano: el stock
-- final se calcula recorriendo el historial, nunca se inventa por separado.
-- =====================================================================
do $$
declare
    v_tenant   uuid := '11111111-1111-1111-1111-111111111111';
    v_area_alm uuid := '22222222-2222-2222-2222-222222222201';
    v_admin    uuid := '44444444-4444-4444-4444-444444444401';
    v_emple    uuid := '44444444-4444-4444-4444-444444444402';
    v_enfer    uuid := '44444444-4444-4444-4444-444444444403';
    -- Áreas de consumo: de dónde sale el material.
    v_consumo  uuid[] := array[
        '22222222-2222-2222-2222-222222222202'::uuid,  -- Urgencias
        '22222222-2222-2222-2222-222222222203'::uuid,  -- Consulta Externa
        '22222222-2222-2222-2222-222222222204'::uuid,  -- Quirófano
        '22222222-2222-2222-2222-222222222205'::uuid   -- Laboratorio
    ];
    r          record;
    n          int;
    d          int;
    v_stock    int;
    v_cant     int;
    v_area     uuid;
    v_usuario  uuid;
    v_fecha    timestamptz;
    v_lote     int;
    v_minimo   int;
    v_objetivo int;
    v_diario   int;
begin
    -- Si ya hay historial no se regenera (el seed es idempotente).
    if exists (select 1 from public.movimientos where tenant_id = v_tenant) then
        return;
    end if;

    for r in
        select id, nombre, row_number() over (order by nombre) as n
        from public.insumos where tenant_id = v_tenant order by nombre
    loop
        n := r.n;
        v_stock := 0;
        -- Tamaño de compra y punto de reorden: varían por insumo pero son
        -- estables entre resets. El mínimo sale del lote (≈1/3 de una compra),
        -- que es como lo fijaría una clínica de verdad.
        v_lote := 24 + (n * 13) % 36;      -- 24..59 por pedido
        v_minimo := greatest(4, v_lote / 3);

        for d in 0..89 loop
            -- 14:00-22:00 UTC = horario de clínica en México (UTC-6). Con la
            -- franja anterior los movimientos salían de madrugada en los
            -- reportes, que es justo cuando nadie surte el almacén.
            v_fecha := date_trunc('day', now() - interval '90 days')
                       + (d * interval '1 day')
                       + ((14 + (n + d) % 9) * interval '1 hour');

            -- Compra: cada insumo se resurte cada ~30 días, desfasado para que
            -- no lleguen todos el mismo día.
            if (d + n * 7) % 30 = 0 then
                v_cant := v_lote;
                v_stock := v_stock + v_cant;
                insert into public.movimientos
                    (tenant_id, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
                values
                    (v_tenant, 'entrada', v_cant, v_fecha, r.id,
                     case when (n + d) % 3 = 0 then v_admin else v_emple end,
                     v_area_alm,
                     case when (n + d) % 4 = 0 then 'Recepción de pedido' else null end);
            end if;

            -- Consumo: cada ~3 días, para que el stock se mantenga en cifras
            -- de clínica pequeña en vez de acumularse sin fin.
            if (d * 5 + n * 11) % 3 = 0 and v_stock > 0 then
                v_cant := 1 + (n * 3 + d) % 5;
                if v_cant >= v_stock then
                    v_cant := greatest(1, v_stock / 2);
                end if;
                v_stock := v_stock - v_cant;
                v_area := v_consumo[1 + (n + d) % 4];
                -- La enfermera solo puede registrar en Urgencias; el resto de
                -- áreas las registra el admin. Es la misma regla que impone el
                -- RPC, así que los datos demo no contradicen a la app.
                if v_area = '22222222-2222-2222-2222-222222222202'::uuid then
                    v_usuario := v_enfer;
                else
                    v_usuario := v_admin;
                end if;
                insert into public.movimientos
                    (tenant_id, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
                values
                    (v_tenant, 'salida', v_cant, v_fecha, r.id, v_usuario, v_area, null);
            end if;
        end loop;

        -- Un par de insumos con ajuste por conteo físico, para que la pantalla
        -- de movimientos y los reportes muestren también ese tipo.
        if n % 11 = 3 and v_stock > 4 then
            v_cant := 2;
            insert into public.movimientos
                (tenant_id, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
            values
                (v_tenant, 'ajuste', v_cant, date_trunc('day', now() - interval '3 days') + interval '16 hours',
                 r.id, v_admin, v_area_alm,
                 'Conteo físico [ajuste ' || v_stock::text || ' -> ' || (v_stock - v_cant)::text || ']');
            v_stock := v_stock - v_cant;
        end if;

        -- Alertas: uno de cada cuatro insumos queda bajo mínimo. Se consigue
        -- gastándolos de verdad, no subiendo el mínimo: así la cifra sigue
        -- siendo creíble y el stock sigue cuadrando con el historial.
        --
        -- El gasto se reparte en los últimos 10 días: de una sola vez salían
        -- salidas de 80 bolsas "para el carro de curaciones", que no se las
        -- cree nadie.
        if n % 4 = 1 then
            v_objetivo := greatest(0, v_minimo - (1 + n % 3));
            if v_stock > v_objetivo then
                v_diario := greatest(1, ceil((v_stock - v_objetivo)::numeric / 10)::int);
                for d in reverse 10..1 loop
                    exit when v_stock <= v_objetivo;
                    v_cant := least(v_stock - v_objetivo, v_diario);
                    v_stock := v_stock - v_cant;
                    insert into public.movimientos
                        (tenant_id, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
                    values
                        (v_tenant, 'salida', v_cant,
                         date_trunc('day', now() - (d * interval '1 day')) + interval '17 hours',
                         r.id, v_enfer, v_consumo[1],
                         case when d = 10 then 'Reposición de carro de curaciones' else null end);
                end loop;
            end if;
        end if;

        update public.insumos
        set stock = v_stock, stock_minimo = v_minimo, actualizado_en = now()
        where id = r.id;
    end loop;
end $$;
