# Compila la PWA y la publica en Vercel.
#
# Existe para que las banderas del build no se olviden. En concreto
# --no-web-resources-cdn: sin ella, Flutter carga CanvasKit y las fuentes desde
# gstatic.com, el CSP las bloquea y la app queda EN BLANCO en produccion.
# Se descubrio de la peor forma posible; no lo repitamos.
#
# Uso:
#   $env:VERCEL_TOKEN = "<token>"
#   .\scripts\publicar.ps1                 # -> produccion
#   .\scripts\publicar.ps1 -Preview        # -> URL de preview (protegida por SSO)

[CmdletBinding()]
param(
    [switch]$Preview,
    [string]$SupabaseUrl = "https://xykmlkwkoshztynmvorp.supabase.co",
    # Clave publicable: viaja dentro del JS de la PWA, no es un secreto.
    # Lo que protege los datos es RLS, no esconder esta clave.
    [string]$SupabaseAnonKey = "sb_publishable_AxxNQ9gktiQWPn-48fFZ-w_L4kVDgzc"
)

$ErrorActionPreference = "Stop"
$raiz = Split-Path $PSScriptRoot -Parent
Set-Location $raiz

if (-not $env:VERCEL_TOKEN) { throw "Falta la variable de entorno VERCEL_TOKEN." }

# El CSP de web/vercel.json y el SUPABASE_URL del build son dos fuentes de
# verdad que DEBEN apuntar al mismo dominio: si divergen, la app compila
# pero el navegador bloquea toda la red en runtime (sin error de build).
$dominioSupabase = ([uri]$SupabaseUrl).Host
$csp = (Get-Content web\vercel.json -Raw)
if ($csp -notmatch [regex]::Escape("https://$dominioSupabase")) {
    throw "web/vercel.json no permite $dominioSupabase en su CSP (connect-src). Sincroniza el dominio antes de publicar."
}
Write-Host "    csp <-> supabase url: ok ($dominioSupabase)" -ForegroundColor DarkGray

Write-Host "==> Verificando el codigo" -ForegroundColor Cyan
flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze fallo: no se publica." }
flutter test
if ($LASTEXITCODE -ne 0) { throw "Los tests fallaron: no se publica." }

Write-Host "==> Compilando la PWA" -ForegroundColor Cyan
flutter build web --release --no-web-resources-cdn `
    --dart-define=SUPABASE_URL=$SupabaseUrl `
    --dart-define=SUPABASE_ANON_KEY=$SupabaseAnonKey
if ($LASTEXITCODE -ne 0) { throw "El build fallo." }

# Red de seguridad: si el build vuelve a apuntar al CDN, no lo subimos.
$config = Get-Content build\web\flutter_bootstrap.js -Raw
if ($config -notmatch '"useLocalCanvasKit":\s*true') {
    throw "El build NO tiene useLocalCanvasKit: saldria en blanco por el CSP. Revisa --no-web-resources-cdn."
}
Write-Host "    canvaskit local: ok" -ForegroundColor DarkGray

# Vercel lee la vinculacion del proyecto desde la carpeta que se sube, y
# build/web se regenera en cada compilacion, asi que se reescribe siempre.
New-Item -ItemType Directory -Force build\web\.vercel | Out-Null
@'
{
  "projectId": "prj_oBkHZFVl2vMcHcprUVyOMXDwUBbP",
  "orgId": "team_XFa2e4xjw9NsaQgU8Zv7jvJa"
}
'@ | Set-Content build\web\.vercel\project.json -Encoding utf8

Write-Host "==> Publicando en Vercel" -ForegroundColor Cyan
Push-Location build\web
try {
    # OJO: no llamar a esta variable $args. Es una variable automatica de
    # PowerShell (los argumentos del script) y el splatting se comporta de otra
    # forma: el script terminaba en silencio sin llegar a subir nada.
    $argumentos = @("vercel@latest", "deploy", "--yes", "--archive=tgz",
                    "--token=$env:VERCEL_TOKEN")
    if (-not $Preview) { $argumentos += "--prod" }
    npx --yes @argumentos
    if ($LASTEXITCODE -ne 0) { throw "El despliegue fallo." }
}
finally { Pop-Location }

if (-not $Preview) {
    Write-Host "`nListo: https://san-jose-inventario.vercel.app" -ForegroundColor Green
}
