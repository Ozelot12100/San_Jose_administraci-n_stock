-- =====================================================================
-- seed.sql  —  Datos demo para desarrollo local (supabase db reset).
-- Crea el tenant "Clínica San José", catálogos base y dos usuarios de
-- Supabase Auth (admin y empleado) con sus perfiles.
-- NO usar en producción: allí el tenant y el admin se crean con el
-- runbook / panel de Supabase. Contraseñas demo, solo local.
-- =====================================================================

do $$
declare
    v_tenant   uuid := '11111111-1111-1111-1111-111111111111';
    v_area_alm uuid := '22222222-2222-2222-2222-222222222201';
    v_area_urg uuid := '22222222-2222-2222-2222-222222222202';
    v_prov1    uuid := '33333333-3333-3333-3333-333333333301';
    v_admin    uuid := '44444444-4444-4444-4444-444444444401';
    v_emple    uuid := '44444444-4444-4444-4444-444444444402';
begin
    -- Tenant
    insert into public.tenants (id, nombre, slug)
    values (v_tenant, 'Clínica San José', 'san-jose')
    on conflict (id) do nothing;

    -- Áreas
    insert into public.areas (id, tenant_id, nombre) values
        (v_area_alm, v_tenant, 'Almacén'),
        (v_area_urg, v_tenant, 'Urgencias')
    on conflict (id) do nothing;

    -- Proveedor
    insert into public.proveedores (id, tenant_id, nombre, telefono, direccion) values
        (v_prov1, v_tenant, 'Distribuidora Médica del Norte', '555-0100', 'Av. Salud 123')
    on conflict (id) do nothing;

    -- Insumos
    insert into public.insumos (id, tenant_id, nombre, descripcion, unidad, stock, stock_minimo, id_proveedor) values
        ('55555555-5555-5555-5555-555555555501', v_tenant, 'Guantes de nitrilo M', 'Caja 100u', 'caja', 40, 10, v_prov1),
        ('55555555-5555-5555-5555-555555555502', v_tenant, 'Jeringa 5ml',          'Estéril',  'unidad', 8, 20, v_prov1),
        ('55555555-5555-5555-5555-555555555503', v_tenant, 'Gasa estéril 10x10',   'Paquete',  'paquete', 120, 30, null)
    on conflict (id) do nothing;

    -- ------------------------------------------------------------------
    -- Usuarios de Supabase Auth (admin y empleado) + identidad email.
    -- pgcrypto vive en el esquema extensions en Supabase.
    -- ------------------------------------------------------------------
    -- Los campos *_token y email_change van como '' (no NULL): GoTrue falla
    -- con "Database error querying schema" si encuentra NULL en ellos.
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
         '', '', '', '', '', '', '', '')
    on conflict (id) do nothing;

    insert into auth.identities (
        provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at
    ) values
        (v_admin::text, v_admin,
         format('{"sub":"%s","email":"admin@sanjose.local"}', v_admin)::jsonb,
         'email', now(), now(), now()),
        (v_emple::text, v_emple,
         format('{"sub":"%s","email":"empleado@sanjose.local"}', v_emple)::jsonb,
         'email', now(), now(), now())
    on conflict (provider, provider_id) do nothing;

    -- Perfiles (extensión de negocio de auth.users)
    insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area, activo) values
        (v_admin, v_tenant, 'admin@sanjose.local',    'Administrador San José', 'administrador', null, true),
        (v_emple, v_tenant, 'empleado@sanjose.local', 'Empleado Almacén',       'empleado', v_area_alm, true)
    on conflict (id) do nothing;
end $$;
