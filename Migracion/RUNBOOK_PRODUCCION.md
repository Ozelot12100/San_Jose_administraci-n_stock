# Runbook de producción — Despliegue Supabase + migración del sistema legacy

Pasos para poner la app en producción para la Clínica San José (y después
venderla a más clínicas). Tiempo estimado: 1-2 horas + pruebas.

---

## ESTADO ACTUAL: el paso 1 ya está hecho ✅

Proyecto Supabase en la nube **ya creado y desplegado** (16/07/2026):

| Dato | Valor |
|---|---|
| Proyecto | `san-jose-inventario` |
| Project ref | `xykmlkwkoshztynmvorp` |
| URL | `https://xykmlkwkoshztynmvorp.supabase.co` |
| Región | East US (North Virginia) |
| Publishable key (va en el build, no es secreto) | `sb_publishable_AxxNQ9gktiQWPn-48fFZ-w_L4kVDgzc` |
| Tenant creado | Clínica San José (`san-jose`) |
| Áreas creadas | Almacén, Urgencias, Consulta Externa |
| Admin inicial | `admin@sanjose.local` (con cambio de contraseña forzado) |

Ya aplicado: las 4 migraciones (`supabase db push`), las Edge Functions
(`crear-usuario`, `resetear-contrasena`) y la verificación de RLS end-to-end.

**Secretos que NO están aquí** (guárdalos en tu gestor de contraseñas):
la contraseña de la base de datos, la contraseña del admin y la `service_role`
key. Si pierdes la contraseña de BD, se restablece en
Project Settings → Database → Reset database password.

> ⚠️ La cuenta de Supabase usada tiene además el proyecto `queor`, que es una
> app de **finanzas personales** distinta. No ejecutes `db push` mientras el
> CLI esté vinculado a ese proyecto. Verifica siempre con `supabase projects list`
> que la columna LINKED apunte a `san-jose-inventario`.

Lo que falta para salir a producción: pasos 2 (respaldo legacy), 3 (migrar
datos reales de la clínica), 4 (publicar la PWA) y 5 (checklist).

---

## 1. Crear el proyecto Supabase (una sola vez) — YA HECHO

1. Crear cuenta/proyecto en [supabase.com](https://supabase.com) (Free tier
   basta para la prueba gratuita; Pro ~$25 USD/mes al vender).
2. Elegir región cercana (p. ej. `us-east-1`) y contraseña fuerte de BD
   (guardarla en un gestor).
3. Vincular el repo local y subir el esquema:

```powershell
supabase login
supabase link --project-ref <ref-del-proyecto>
supabase db push                       # aplica supabase/migrations/ (esquema+RLS+RPC)
supabase functions deploy crear-usuario
supabase functions deploy resetear-contrasena
```

> NO ejecutar `supabase/seed.sql` en producción: es solo para desarrollo local.

## 2. Respaldo del sistema legacy (en el servidor viejo de la clínica)

```powershell
& "C:\...\mysqldump.exe" --user=root -p --single-transaction --routines `
    clinica_san_jose > legacy_backup_$(Get-Date -Format yyyyMMdd).sql
```

Guardar el respaldo FUERA del repo (contiene contraseñas en texto plano).

## 3. Migrar los datos legacy

En una máquina con acceso al MySQL viejo y `psql` (o Docker):

```powershell
# 3a. Exportar a TSV desde el MySQL legacy
.\Migracion\export_legacy.ps1 -MysqlBin "C:\...\mysql.exe" -Password <pwd-root> `
    -Database clinica_san_jose -OutDir .\Migracion\out

# 3b. Colocar los TSV donde psql pueda leerlos como /tmp/legacy/ y ejecutar:
psql "postgresql://postgres:<pwd>@db.<ref>.supabase.co:5432/postgres" `
  -v tenant_nombre="Clínica San José" -v tenant_slug=san-jose `
  -v zona_horaria=America/Mexico_City -v email_dominio=sanjose.local `
  -f Migracion/import_legacy.sql
```

El script es todo-o-nada y termina con `IMPORT OK: N areas, ... N movimientos`
verificando conteos y stock exactos. Resultado para los usuarios migrados:

- Entran con su **contraseña vieja UNA vez** (correo = `<usuario>@sanjose.local`).
- La app les **fuerza a definir contraseña nueva** en ese primer acceso.

Borrar `Migracion/out/` después del import (contiene contraseñas legacy).

## 4. Publicar la PWA

```powershell
flutter build web --release `
  --dart-define=SUPABASE_URL=https://xykmlkwkoshztynmvorp.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_AxxNQ9gktiQWPn-48fFZ-w_L4kVDgzc
```

Subir `build/web/` a Cloudflare Pages / Vercel / Netlify (gratis, HTTPS
automático). Compartir la URL con la clínica: desde el navegador del teléfono
o PC pueden "Instalar app" (PWA).

## 5. Checklist post-despliegue

- [ ] Login con un usuario migrado + cambio forzado de contraseña funciona.
- [ ] Registrar entrada y salida actualiza stock; salida sin stock se rechaza.
- [ ] Un empleado NO puede registrar en otra área ni ver el menú de admin.
- [ ] Reporte PDF y CSV descargan desde un teléfono.
- [ ] Apagar la API .NET legacy y dejar de usar el MySQL viejo (conservar el
      respaldo 6+ meses).
- [ ] En el panel de Supabase: Auth → deshabilitar signups públicos
      (las altas son solo vía Edge Function del admin).

## 6. Alta de una clínica nueva (venta)

```sql
insert into tenants (nombre, slug) values ('Clínica Nueva', 'clinica-nueva');
```

Crear su primer admin (Auth → Add user + fila en `perfiles` con su `tenant_id`,
`rol='administrador'`, `debe_cambiar_contrasena=true`). RLS aísla sus datos de
las demás clínicas automáticamente; no hay que desplegar nada más.
