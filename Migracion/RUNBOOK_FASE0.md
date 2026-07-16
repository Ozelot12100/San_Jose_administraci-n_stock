# Runbook Fase 0 — Congelación y saneamiento (ejecutar EN EL SERVIDOR REAL)

> La base de datos `clinica_san_jose` NO existe en la máquina de desarrollo.
> Estos pasos se ejecutan en el servidor MySQL de la clínica (donde corre la API legacy)
> ANTES del cutover. Los pasos de git ya están hechos en el repo (tag `legacy-final`, rama `rebuild`).

## 1. Respaldo completo de la BD legacy

```powershell
& "C:\Program Files\MySQL\MySQL Server X.Y\bin\mysqldump.exe" `
  --user=root -p --single-transaction --routines --triggers `
  clinica_san_jose > legacy_backup_$(Get-Date -Format yyyyMMdd).sql
```

Guardar el archivo FUERA del repositorio (está gitignoreado por seguridad: contiene
contraseñas de usuarios en texto plano). Verificar que el archivo pesa > 0 bytes y
contiene `CREATE TABLE`.

## 2. Rotación de credenciales (las actuales root/root están comprometidas en el historial de git)

Conectarse como root y ejecutar (SUSTITUIR las contraseñas de ejemplo por valores
generados — p. ej. `[System.Web.Security.Membership]::GeneratePassword(24,4)` o un gestor):

```sql
-- 2a. Rotar root (elegir contraseña fuerte y guardarla en el gestor de la clínica)
ALTER USER 'root'@'localhost' IDENTIFIED BY '<NUEVA_PASSWORD_ROOT_FUERTE>';

-- 2b. Usuario de aplicación con privilegio mínimo sobre la BD NUEVA
CREATE DATABASE IF NOT EXISTS san_jose CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'sanjose_app'@'localhost' IDENTIFIED BY '<PASSWORD_APP_FUERTE>';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP, INDEX, REFERENCES
  ON san_jose.* TO 'sanjose_app'@'localhost';
-- Si la API corre en otra máquina que el MySQL, duplicar con 'sanjose_app'@'<ip-api>'.

-- 2c. Solo lectura sobre la legacy para el script de import
GRANT SELECT ON clinica_san_jose.* TO 'sanjose_app'@'localhost';

FLUSH PRIVILEGES;
```

> Nota: `CREATE/ALTER/DROP/INDEX/REFERENCES` son necesarios porque la API nueva aplica
> migraciones EF Core al arrancar (`Database.Migrate()`). Si se prefiere aplicar
> migraciones manualmente con un usuario administrador, se pueden retirar esos GRANTs
> y dejar solo `SELECT, INSERT, UPDATE, DELETE`.

## 3. Configurar los secretos de la API nueva (en el servidor)

Variables de entorno del servicio de Windows que hospeda la API:

```
ConnectionStrings__Default = Server=localhost;Database=san_jose;User Id=sanjose_app;Password=<PASSWORD_APP_FUERTE>;
Jwt__Key                   = <256 bits aleatorios en base64: [Convert]::ToBase64String((1..32 | %{Get-Random -Max 256}))>
SANJOSE_ADMIN_PASSWORD     = <contraseña inicial del admin; se fuerza cambio al primer login>
```

En desarrollo se usa `dotnet user-secrets` (ver README del backend nuevo).

## 4. Verificación

- [ ] `legacy_backup_*.sql` creado y almacenado fuera del repo.
- [ ] Login con `root` y contraseña nueva funciona; con `root/root` falla.
- [ ] `mysql -u sanjose_app -p san_jose -e "SELECT 1;"` funciona.
- [ ] La API legacy sigue funcionando (usa root — actualizar su appsettings.json local
      con la nueva contraseña de root SOLO en el servidor, sin commitearlo) hasta el cutover.
