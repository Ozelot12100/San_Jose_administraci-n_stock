-- =====================================================================
-- import_legacy.sql — Importa los TSV del MySQL legacy al esquema nuevo
-- de Supabase/Postgres. Idempotente por slug de tenant; todo-o-nada
-- (una sola transacción con verificación integrada).
--
-- Prerrequisito: TSVs de export_legacy.ps1 accesibles para psql en
-- /tmp/legacy/ (en local: docker cp Migracion/out/. <db>:/tmp/legacy/).
--
-- Uso:
--   psql ... -v tenant_nombre="Clínica San José" -v tenant_slug=san-jose \
--            -v zona_horaria=America/Mexico_City -v email_dominio=sanjose.local \
--            -f Migracion/import_legacy.sql
--
-- Decisiones (del plan aprobado):
--  * Usuarios legacy: email sintético <usuario>@<dominio>; contraseña
--    legacy re-hasheada con bcrypt para que entren UNA vez, con
--    debe_cambiar_contrasena = true (reset forzado en primer login).
--  * Roles: 'admin'/'administrador' -> administrador; resto -> empleado.
--  * Empleado sin área (legacy lo permitía) -> área fallback (la de más
--    movimientos o la primera).
--  * Fechas legacy en hora local -> UTC vía zona_horaria.
--  * tipo_movimiento fuera de entrada/salida aborta el import.
-- =====================================================================
\set ON_ERROR_STOP on

begin;

-- ---------------------------------------------------------------------
-- 1. Staging: todo texto, casteo controlado después.
-- ---------------------------------------------------------------------
drop schema if exists legacy_import cascade;
create schema legacy_import;

create table legacy_import.areas       (id_area text, nombre_area text);
create table legacy_import.proveedores (id_proveedor text, nombre_proveedor text, telefono text, direccion text);
create table legacy_import.insumos     (id_insumo text, nombre_insumo text, descripcion text, unidad text, stock text, stock_minimo text, id_proveedor text);
create table legacy_import.usuarios    (id_usuario text, usuario text, contrasena text, rol text, activo text, id_area text);
create table legacy_import.movimientos (id_movimiento text, tipo_movimiento text, fecha text, cantidad text, id_insumo text, id_usuario text, id_area text);

\copy legacy_import.areas       from '/tmp/legacy/areas.tsv'
\copy legacy_import.proveedores from '/tmp/legacy/proveedores.tsv'
\copy legacy_import.insumos     from '/tmp/legacy/insumos.tsv'
\copy legacy_import.usuarios    from '/tmp/legacy/usuarios.tsv'
\copy legacy_import.movimientos from '/tmp/legacy/movimientos.tsv'

-- mysql --batch representa NULL como texto: normalizar a NULL real.
update legacy_import.proveedores set telefono = nullif(nullif(telefono,''),'NULL'),
                                     direccion = nullif(nullif(direccion,''),'NULL');
update legacy_import.insumos     set descripcion = nullif(nullif(descripcion,''),'NULL'),
                                     unidad = nullif(nullif(unidad,''),'NULL'),
                                     id_proveedor = nullif(nullif(id_proveedor,''),'NULL');
update legacy_import.usuarios    set id_area = nullif(nullif(id_area,''),'NULL'),
                                     contrasena = nullif(nullif(contrasena,''),'NULL');

-- ---------------------------------------------------------------------
-- 2. Tenant destino + mapeos id legacy -> uuid nuevo.
-- ---------------------------------------------------------------------
insert into public.tenants (nombre, slug)
values (:'tenant_nombre', :'tenant_slug')
on conflict (slug) do update set nombre = excluded.nombre;

select id as tenant_id from public.tenants where slug = :'tenant_slug' \gset

alter table legacy_import.areas       add column nuevo_id uuid default gen_random_uuid();
alter table legacy_import.proveedores add column nuevo_id uuid default gen_random_uuid();
alter table legacy_import.insumos     add column nuevo_id uuid default gen_random_uuid();
alter table legacy_import.usuarios    add column nuevo_id uuid default gen_random_uuid();

-- ---------------------------------------------------------------------
-- 3. Catálogos
-- ---------------------------------------------------------------------
insert into public.areas (id, tenant_id, nombre, activo)
select nuevo_id, :'tenant_id', trim(nombre_area), true
  from legacy_import.areas;

insert into public.proveedores (id, tenant_id, nombre, telefono, direccion, activo)
select nuevo_id, :'tenant_id', trim(nombre_proveedor), telefono, left(direccion, 300), true
  from legacy_import.proveedores;

insert into public.insumos (id, tenant_id, nombre, descripcion, unidad, stock, stock_minimo, id_proveedor, activo)
select i.nuevo_id, :'tenant_id', trim(i.nombre_insumo), left(i.descripcion, 500), i.unidad,
       i.stock::int, i.stock_minimo::int, p.nuevo_id, true
  from legacy_import.insumos i
  left join legacy_import.proveedores p on p.id_proveedor = i.id_proveedor;

-- ---------------------------------------------------------------------
-- 4. Usuarios -> auth.users + perfiles
--    Área fallback para empleados legacy sin área: la de más movimientos.
-- ---------------------------------------------------------------------
select a.nuevo_id as area_fallback
  from legacy_import.areas a
  left join legacy_import.movimientos m on m.id_area = a.id_area
 group by a.nuevo_id
 order by count(m.id_movimiento) desc, a.nuevo_id
 limit 1 \gset

-- Campos *_token como '' (no NULL): GoTrue no tolera NULL en ellos.
insert into auth.users (instance_id, id, aud, role, email, encrypted_password,
                        email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                        created_at, updated_at,
                        confirmation_token, recovery_token,
                        email_change, email_change_token_new, email_change_token_current,
                        phone_change, phone_change_token, reauthentication_token)
select '00000000-0000-0000-0000-000000000000',
       u.nuevo_id, 'authenticated', 'authenticated',
       regexp_replace(lower(trim(u.usuario)), '[^a-z0-9._-]', '.', 'g') || '@' || :'email_dominio',
       extensions.crypt(coalesce(u.contrasena, gen_random_uuid()::text), extensions.gen_salt('bf')),
       now(),
       '{"provider":"email","providers":["email"]}'::jsonb,
       jsonb_build_object('nombre_completo', trim(u.usuario)),
       now(), now(),
       '', '', '', '', '', '', '', ''
  from legacy_import.usuarios u;

insert into auth.identities (provider_id, user_id, identity_data, provider,
                             last_sign_in_at, created_at, updated_at)
select u.nuevo_id::text, u.nuevo_id,
       jsonb_build_object('sub', u.nuevo_id::text,
                          'email', regexp_replace(lower(trim(u.usuario)), '[^a-z0-9._-]', '.', 'g') || '@' || :'email_dominio'),
       'email', now(), now(), now()
  from legacy_import.usuarios u;

insert into public.perfiles (id, tenant_id, email, nombre_completo, rol, id_area, activo, debe_cambiar_contrasena)
select u.nuevo_id, :'tenant_id',
       regexp_replace(lower(trim(u.usuario)), '[^a-z0-9._-]', '.', 'g') || '@' || :'email_dominio',
       trim(u.usuario),
       case when lower(trim(u.rol)) in ('admin', 'administrador')
            then 'administrador'::public.rol_usuario
            else 'empleado'::public.rol_usuario end,
       case when lower(trim(u.rol)) in ('admin', 'administrador')
            then a.nuevo_id                                            -- admin conserva su área si la tenía (puede ser NULL)
            else coalesce(a.nuevo_id, (:'area_fallback')::uuid) end,   -- empleado SIEMPRE con área
       (u.activo::int = 1),
       true                                                   -- reset forzado: contraseñas legacy comprometidas
  from legacy_import.usuarios u
  left join legacy_import.areas a on a.id_area = u.id_area;

-- ---------------------------------------------------------------------
-- 5. Movimientos (ledger histórico). Falla si hay tipos desconocidos.
-- ---------------------------------------------------------------------
do $$
declare v_malos integer;
begin
    select count(*) into v_malos
      from legacy_import.movimientos
     where lower(trim(tipo_movimiento)) not in ('entrada', 'salida');
    if v_malos > 0 then
        raise exception 'IMPORT ABORTADO: % movimientos con tipo desconocido', v_malos;
    end if;
end $$;

insert into public.movimientos (tenant_id, tipo, cantidad, fecha_utc, id_insumo, id_usuario, id_area, observaciones)
select :'tenant_id',
       lower(trim(m.tipo_movimiento))::public.tipo_movimiento,
       m.cantidad::int,
       (m.fecha::timestamp at time zone :'zona_horaria'),
       i.nuevo_id, u.nuevo_id, a.nuevo_id,
       'importado del sistema legacy (id ' || m.id_movimiento || ')'
  from legacy_import.movimientos m
  join legacy_import.insumos  i on i.id_insumo  = m.id_insumo
  join legacy_import.usuarios u on u.id_usuario = m.id_usuario
  join legacy_import.areas    a on a.id_area    = m.id_area;

-- ---------------------------------------------------------------------
-- 6. Verificación integrada: conteos exactos + stock idéntico al legacy.
-- psql no expande variables dentro de $$...$$: se pasa por GUC de sesión.
-- ---------------------------------------------------------------------
select set_config('import.tenant_id', :'tenant_id', true);

do $$
declare
    v_tenant uuid := current_setting('import.tenant_id')::uuid;
    v_esp bigint; v_obt bigint; v_dif bigint;
begin
    select count(*) into v_esp from legacy_import.areas;
    select count(*) into v_obt from public.areas where tenant_id = v_tenant;
    if v_esp <> v_obt then raise exception 'VERIFICACION: areas %/% ', v_obt, v_esp; end if;

    select count(*) into v_esp from legacy_import.proveedores;
    select count(*) into v_obt from public.proveedores where tenant_id = v_tenant;
    if v_esp <> v_obt then raise exception 'VERIFICACION: proveedores %/%', v_obt, v_esp; end if;

    select count(*) into v_esp from legacy_import.insumos;
    select count(*) into v_obt from public.insumos where tenant_id = v_tenant;
    if v_esp <> v_obt then raise exception 'VERIFICACION: insumos %/%', v_obt, v_esp; end if;

    select count(*) into v_esp from legacy_import.usuarios;
    select count(*) into v_obt from public.perfiles where tenant_id = v_tenant;
    if v_esp <> v_obt then raise exception 'VERIFICACION: usuarios %/%', v_obt, v_esp; end if;

    select count(*) into v_esp from legacy_import.movimientos;
    select count(*) into v_obt from public.movimientos where tenant_id = v_tenant;
    if v_esp <> v_obt then raise exception 'VERIFICACION: movimientos %/%', v_obt, v_esp; end if;

    -- El stock importado debe ser EXACTAMENTE el del legacy, insumo por insumo.
    select count(*) into v_dif
      from legacy_import.insumos li
      join public.insumos ni on ni.id = li.nuevo_id
     where ni.stock <> li.stock::int;
    if v_dif > 0 then raise exception 'VERIFICACION: % insumos con stock distinto', v_dif; end if;

    raise notice 'IMPORT OK: % areas, % proveedores, % insumos, % usuarios, % movimientos',
        (select count(*) from public.areas where tenant_id = v_tenant),
        (select count(*) from public.proveedores where tenant_id = v_tenant),
        (select count(*) from public.insumos where tenant_id = v_tenant),
        (select count(*) from public.perfiles where tenant_id = v_tenant),
        (select count(*) from public.movimientos where tenant_id = v_tenant);
end $$;

drop schema legacy_import cascade;

commit;
\echo '=== IMPORT LEGACY COMPLETADO Y VERIFICADO ==='
