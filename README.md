# Inventario San José — PWA multi-clínica

Sistema de inventario para clínicas: insumos, movimientos de stock, alertas,
usuarios por rol y reportes. **Corre en cualquier móvil o PC desde un enlace**
(PWA instalable), con datos y seguridad en **Supabase** (Postgres + Auth + RLS).

**En producción: https://san-jose-inventario.vercel.app**

Para publicar cambios: `$env:VERCEL_TOKEN = "<token>"` y luego
`.\scripts\publicar.ps1` (verifica, compila y sube). Detalles y avisos del
despliegue en [Migracion/RUNBOOK_PRODUCCION.md](Migracion/RUNBOOK_PRODUCCION.md).

## Arquitectura

| Capa | Tecnología |
|---|---|
| Frontend | Flutter Web (PWA) · Riverpod · go_router · freezed |
| Backend | Supabase: Postgres 15+, Auth (JWT + bcrypt), Row Level Security, Edge Functions |
| Multi-tenant | Columna `tenant_id` + políticas RLS: cada clínica solo ve sus datos |
| Stock | RPCs transaccionales `registrar_movimiento`/`ajustar_stock` sobre funciones internas (`FOR UPDATE`, `CHECK stock >= 0`); solo los ajustes referencian al movimiento corregido (`id_movimiento_ajustado`) |
| Auditoría | `movimientos` es un ledger inmutable; correcciones vía tipo `ajuste`. `insumos.stock` no es escribible desde el cliente (`grant` por columna): el saldo solo se mueve por las RPC, así que todo cambio queda en el historial |
| Reportes | Generados en el cliente (PDF/CSV) con sanitización anti fórmula-injection |

Reglas de negocio clave, **garantizadas por la base de datos** (no por el cliente):

- Un **empleado** solo registra movimientos en **su área**; un **administrador** en cualquiera.
- Solo administradores gestionan catálogos (insumos, áreas, proveedores) y usuarios.
- El stock nunca queda negativo y **cada cambio de stock deja movimiento**, incluido
  el stock inicial al dar de alta un insumo (entra como `entrada`). Ni siquiera un
  administrador puede alterar el saldo sin dejar rastro.
- Usuarios nuevos y restablecidos entran con **cambio de contraseña forzado**.
- Desactivar un usuario le corta el acceso de inmediato.

## Desarrollo local

Requisitos: Flutter 3.41+, Docker Desktop, [Supabase CLI](https://supabase.com/docs/guides/cli).

```powershell
supabase start                        # levanta Postgres+Auth locales, aplica supabase/migrations y seed.sql
supabase functions serve --no-verify-jwt   # sirve las Edge Functions (alta/reset de usuarios)
flutter run -d chrome                 # la app apunta al stack local por defecto (lib/core/env.dart)
```

El seed local (`supabase/seed.sql`) trae un inventario clínico **inventado** pero
realista: 24 insumos, 5 áreas, 4 proveedores y ~3 meses de historial, con varios
insumos bajo mínimo para ver las alertas. Se genera con aritmética determinista
(sin `random()`), así que dos `db reset` dan los mismos datos y las capturas y
reportes se pueden comparar entre ejecuciones.

Usuarios demo del seed local:

| Usuario | Contraseña | Rol |
|---|---|---|
| `admin@sanjose.local` | `Admin123!` | administrador |
| `empleado@sanjose.local` | `Empleado123!` | empleado (Almacén) |
| `enfermera@sanjose.local` | `Empleado123!` | empleado (Urgencias) |
| `exempleado@sanjose.local` | `Empleado123!` | empleado **inactivo** (para ver la baja) |

Verificación (las tres suites corren también en CI en cada push/PR):

```powershell
flutter analyze ; flutter test   # análisis + 31 tests (sesión, guard, modelos, CSV)
supabase test db                 # 122 aserciones pgTAP: RLS, RPCs, ledger inmutable
# Edge Functions (Deno local o vía Docker):
docker run --rm -v "${PWD}/supabase/functions:/app" -w /app denoland/deno:2.1.4 test --allow-env
```

## Build de producción (PWA)

```powershell
flutter build web --release `
  --dart-define=SUPABASE_URL=https://<proyecto>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<anon-o-publishable-key>
```

El resultado (`build/web/`) es estático: se hospeda en Cloudflare Pages, Vercel,
Netlify o cualquier servidor de archivos. Despliegue completo y migración de los
datos del sistema viejo: ver **[Migracion/RUNBOOK_PRODUCCION.md](Migracion/RUNBOOK_PRODUCCION.md)**.

## Estructura del repo

```
lib/                  frontend (features/<dominio>/{data,domain,presentation})
supabase/migrations/  baseline v2: esquema, RLS/grants y RPCs (fuente de verdad de la BD)
supabase/functions/   Edge Functions (handlers testeables + _shared/): crear-usuario, resetear-contrasena
supabase/tests/       suite pgTAP (supabase test db): 122 aserciones de comportamiento
test/                 tests Dart (máquina de sesión, guard del router, modelos, exportador)
.github/workflows/    CI: pgTAP + Deno + Flutter en paralelo
Migracion/            pipeline MySQL legacy -> Supabase + runbooks
legacy/               archivo histórico: app anterior + migraciones v1 (nada lo referencia)
```

La app se distribuye SOLO como PWA (web/): no hay carpetas de plataformas
nativas. Si algún día se quisiera un build nativo: `flutter create .`
las regenera.

## Multi-tenant: dar de alta otra clínica

1. Insertar el tenant: `insert into tenants (nombre, slug) values ('Clínica X', 'clinica-x');`
2. Crear su primer administrador (panel de Supabase Auth o Edge Function) con
   perfil `rol = 'administrador'` y ese `id_tenant`.
3. Listo: RLS aísla sus datos; la misma PWA sirve a todas las clínicas.
