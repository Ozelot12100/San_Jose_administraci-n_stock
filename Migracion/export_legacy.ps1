# =====================================================================
# export_legacy.ps1 — Exporta las 5 tablas del MySQL legacy a TSV.
# Uso:
#   .\Migracion\export_legacy.ps1 -MysqlBin "C:\Program Files\MySQL\MySQL Server 9.4\bin\mysql.exe" `
#       -User root -Password root -Database clinica_san_jose -OutDir .\Migracion\out
# El resultado (out\*.tsv) es la entrada de import_legacy.sql.
# Los TSV contienen contraseñas en claro del sistema viejo: NO versionar
# (la carpeta Migracion/out está bajo .gitignore) y borrar tras el cutover.
# =====================================================================
param(
    [string]$MysqlBin = "mysql",
    [string]$MysqlHost = "localhost",
    [string]$User = "root",
    [Parameter(Mandatory = $true)][string]$Password,
    [string]$Database = "clinica_san_jose",
    [string]$OutDir = ".\Migracion\out"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# --batch: TSV con NULL como \N y escapes de tab/nl compatibles con COPY de Postgres.
# --skip-column-names: sin encabezados. utf8mb4 para acentos.
function Export-Query([string]$Name, [string]$Query) {
    $outFile = Join-Path $OutDir "$Name.tsv"
    & $MysqlBin --batch --skip-column-names --default-character-set=utf8mb4 `
        -h $MysqlHost -u $User "-p$Password" $Database -e $Query |
        Out-File -FilePath $outFile -Encoding utf8
    $lineas = (Get-Content $outFile | Measure-Object -Line).Lines
    Write-Host ("  {0,-12} {1,5} filas -> {2}" -f $Name, $lineas, $outFile)
}

Write-Host "Exportando '$Database' desde $MysqlHost..."
Export-Query "areas"       "SELECT id_area, nombre_area FROM areas ORDER BY id_area"
Export-Query "proveedores" "SELECT id_proveedor, nombre_proveedor, telefono, direccion FROM proveedores ORDER BY id_proveedor"
Export-Query "insumos"     "SELECT id_insumo, nombre_insumo, descripcion, unidad, stock, stock_minimo, id_proveedor FROM insumos ORDER BY id_insumo"
Export-Query "usuarios"    "SELECT id_usuario, usuario, contrasena, rol, activo, id_area FROM usuarios ORDER BY id_usuario"
Export-Query "movimientos" "SELECT id_movimiento, tipo_movimiento, fecha, cantidad, id_insumo, id_usuario, id_area FROM movimientos ORDER BY id_movimiento"
Write-Host "Listo. Ejecuta ahora import_legacy.sql contra Postgres (ver README de Migracion)."
