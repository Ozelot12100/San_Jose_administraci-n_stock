-- =====================================================================
-- legacy_muestra.sql — Recrea el esquema MySQL legacy con datos sintéticos
-- que replican sus defectos reales (roles con 3 convenciones, contraseñas
-- en texto plano, fechas locales, proveedor NULL). SOLO para probar el
-- pipeline de importación en desarrollo:
--   mysql -u root -p < Migracion/legacy_muestra.sql
-- Usa el nombre 'legacy_prueba_import' (NUNCA el de producción) para que
-- este script no pueda tocar una BD real ni por accidente. En el cutover
-- real este paso NO existe: se exporta desde la BD clinica_san_jose viva
-- con export_legacy.ps1 -Database clinica_san_jose.
-- =====================================================================
DROP DATABASE IF EXISTS legacy_prueba_import;
CREATE DATABASE legacy_prueba_import CHARACTER SET utf8mb4;
USE legacy_prueba_import;

CREATE TABLE areas (
    id_area INT AUTO_INCREMENT PRIMARY KEY,
    nombre_area VARCHAR(50) NOT NULL
);

CREATE TABLE proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre_proveedor VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    direccion TEXT
);

CREATE TABLE insumos (
    id_insumo INT AUTO_INCREMENT PRIMARY KEY,
    nombre_insumo VARCHAR(100) NOT NULL,
    descripcion TEXT,
    unidad VARCHAR(20),
    stock INT NOT NULL DEFAULT 0,
    stock_minimo INT NOT NULL DEFAULT 0,
    id_proveedor INT NULL,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor) ON DELETE SET NULL
);

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(50) NOT NULL,
    contrasena VARCHAR(100),
    rol VARCHAR(20) DEFAULT 'empleado',
    activo TINYINT(1) NOT NULL DEFAULT 1,
    id_area INT NULL,
    FOREIGN KEY (id_area) REFERENCES areas(id_area)
);

CREATE TABLE movimientos (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    tipo_movimiento VARCHAR(20) NOT NULL,
    fecha DATETIME(6) NOT NULL,
    cantidad INT NOT NULL,
    id_insumo INT NOT NULL,
    id_usuario INT NOT NULL,
    id_area INT NOT NULL,
    FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY (id_area) REFERENCES areas(id_area) ON DELETE CASCADE
);

-- Datos con los defectos reales del sistema viejo
INSERT INTO areas (id_area, nombre_area) VALUES
    (1, 'Urgencias'), (2, 'Consulta Externa'), (5, 'Administración');

INSERT INTO proveedores (nombre_proveedor, telefono, direccion) VALUES
    ('Distribuidora Médica del Norte', '555-0100', 'Av. Salud 123'),
    ('Farmacéutica González', NULL, NULL);

INSERT INTO insumos (nombre_insumo, descripcion, unidad, stock, stock_minimo, id_proveedor) VALUES
    ('Guantes de nitrilo M', 'Caja 100 unidades', 'caja', 42, 10, 1),
    ('Jeringa 5ml', 'Estéril desechable', 'unidad', 15, 20, 1),
    ('Gasa estéril 10x10', NULL, 'paquete', 200, 30, NULL);

-- Tres convenciones de rol distintas + contraseñas en texto plano (defecto legacy)
INSERT INTO usuarios (usuario, contrasena, rol, activo, id_area) VALUES
    ('david',   'david123',  'admin',         1, 5),
    ('adminSJ', 'clave2024', 'administrador', 1, 5),
    ('maria',   'maria456',  'empleado',      1, 1),
    ('baja.per', 'x',        'empleado',      0, NULL);

INSERT INTO movimientos (tipo_movimiento, fecha, cantidad, id_insumo, id_usuario, id_area) VALUES
    ('entrada', '2025-05-10 09:30:00', 50, 1, 1, 5),
    ('salida',  '2025-05-11 14:15:00',  8, 1, 3, 1),
    ('entrada', '2025-06-01 08:00:00', 20, 2, 2, 5),
    ('salida',  '2025-06-02 16:45:00',  5, 2, 3, 1),
    ('entrada', '2025-06-20 10:00:00', 200, 3, 1, 5);
