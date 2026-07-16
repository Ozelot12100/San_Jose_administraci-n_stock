# Runbook de producción — Despliegue Supabase + migración del sistema legacy

Pasos para poner la app en producción para la Clínica San José (y después
venderla a más clínicas). Tiempo estimado: 1-2 horas + pruebas.

---

## ESTADO ACTUAL: pasos 1 y 4 ya están hechos ✅

**La app está publicada y funcionando en https://san-jose-inventario.vercel.app**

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

PWA publicada (16/07/2026):

| Dato | Valor |
|---|---|
| URL para la clínica | `https://san-jose-inventario.vercel.app` |
| Hosting | Vercel, equipo `davids-projects-e4cce3ca`, proyecto `san-jose-inventario` |
| Publicar cambios | `.\scripts\publicar.ps1` (con `$env:VERCEL_TOKEN` puesto) |

Ya aplicado: las 4 migraciones (`supabase db push`), las Edge Functions
(`crear-usuario`, `resetear-contrasena`), la verificación de RLS end-to-end,
el cierre del registro público y `site_url` apuntando a la PWA.

**Secretos que NO están aquí** (guárdalos en tu gestor de contraseñas):
la contraseña de la base de datos, la contraseña del admin y la `service_role`
key. Si pierdes la contraseña de BD, se restablece en
Project Settings → Database → Reset database password.

> ⚠️ La cuenta de Supabase usada tiene además el proyecto `queor`, que es una
> app de **finanzas personales** distinta. No ejecutes `db push` mientras el
> CLI esté vinculado a ese proyecto. Verifica siempre con `supabase projects list`
> que la columna LINKED apunte a `san-jose-inventario`.

Lo que falta para salir a producción: pasos 2 (respaldo legacy), 3 (migrar
datos reales de la clínica) y 5 (checklist).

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

## 4. Publicar la PWA — YA HECHO

```powershell
$env:VERCEL_TOKEN = "<token>"
.\scripts\publicar.ps1
```

El script verifica (`analyze` + `test`), compila y sube. Publica en
https://san-jose-inventario.vercel.app. Desde el móvil o el PC, la clínica
puede usarla en el navegador o instalarla (menú del navegador → "Instalar app").

**No compiles a mano sin `--no-web-resources-cdn`.** Sin esa bandera, Flutter
carga CanvasKit y las fuentes desde `gstatic.com`; el CSP las bloquea y la app
sale **en blanco**. El script lo pone y además aborta si el build no quedó con
`useLocalCanvasKit`. Como efecto secundario bueno: la app no depende de los
servidores de Google, así que funciona aunque el firewall de la clínica los bloquee.

Notas del despliegue:

- La URL estable (`san-jose-inventario.vercel.app`) es pública; las URL de cada
  deployment individual quedan protegidas por el SSO de Vercel. Comparte solo la estable.
- `web/vercel.json` lleva el CSP y las cabeceras de seguridad, y Flutter lo copia
  al build en cada compilación. Si algún día cambia el proyecto de Supabase, hay
  que actualizar el `connect-src` de ese archivo o la app no podrá hablar con la API.
- Queda un aviso en consola: la fuente Roboto de respaldo se bloquea por CSP. Es
  inofensivo — empaquetamos Inter, que cubre el español completo. Se deja bloqueado
  a propósito para no pedirle una fuente a Google en cada carga.
- El service worker (`web/sw.js`) es mínimo a propósito: **no cachea la app**, solo
  sirve la página "sin conexión". Flutter 3.41 dejó de generar el suyo porque
  cachear dejaba a la gente clavada en versiones viejas; no reintroducir eso.

## 5. Checklist post-despliegue

- [ ] Login con un usuario migrado + cambio forzado de contraseña funciona.
- [ ] Registrar entrada y salida actualiza stock; salida sin stock se rechaza.
- [ ] Un empleado NO puede registrar en otra área ni ver el menú de admin.
- [ ] Reporte PDF y CSV descargan desde un teléfono.
- [ ] Apagar la API .NET legacy y dejar de usar el MySQL viejo (conservar el
      respaldo 6+ meses).
- [x] Auth → registro público deshabilitado y mínimo de 8 caracteres.
      Verificado: un intento de alta responde `422 signup_disabled`. Importa
      porque la clave publicable viaja en el JS de la PWA: sin esto, cualquiera
      podía crearse una cuenta. Las altas son solo vía Edge Function del admin.

## 6. Alta de una clínica nueva (venta)

```sql
insert into tenants (nombre, slug) values ('Clínica Nueva', 'clinica-nueva');
```

Crear su primer admin (Auth → Add user + fila en `perfiles` con su `tenant_id`,
`rol='administrador'`, `debe_cambiar_contrasena=true`). RLS aísla sus datos de
las demás clínicas automáticamente; no hay que desplegar nada más.
