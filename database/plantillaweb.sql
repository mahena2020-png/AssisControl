-- Script de creación de la base de datos PlantillaWeb.
-- Pensado para poder ejecutarse varias veces sin fallar (todo valida "si no existe" antes de crear).

-- 1) Base de datos
IF DB_ID(N'PlantillaWeb') IS NULL
BEGIN
    CREATE DATABASE PlantillaWeb;
END
GO

USE PlantillaWeb;
GO

-- 2) Login propio de la aplicación (nunca se usa "sa" desde el código)
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'plantilla_app')
BEGIN
    CREATE LOGIN plantilla_app WITH PASSWORD = N'Plantilla#2025', CHECK_POLICY = OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'plantilla_app')
BEGIN
    CREATE USER plantilla_app FOR LOGIN plantilla_app;
    ALTER ROLE db_datareader ADD MEMBER plantilla_app;
    ALTER ROLE db_datawriter ADD MEMBER plantilla_app;
END
GO

-- 3) Tabla de roles
IF OBJECT_ID(N'dbo.rol', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.rol (
        id_rol INT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(50) NOT NULL UNIQUE
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.rol WHERE nombre = 'Administrador')
    INSERT INTO dbo.rol (nombre) VALUES ('Administrador');
IF NOT EXISTS (SELECT 1 FROM dbo.rol WHERE nombre = 'Usuario')
    INSERT INTO dbo.rol (nombre) VALUES ('Usuario');
GO

-- 4) Tabla de usuarios
IF OBJECT_ID(N'dbo.usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.usuario (
        id_usuario     INT IDENTITY(1,1) PRIMARY KEY,
        nombres        VARCHAR(100)  NOT NULL,
        apellidos      VARCHAR(100)  NOT NULL,
        dni            CHAR(8)       NOT NULL UNIQUE,
        email          VARCHAR(150)  NULL,
        usuario        VARCHAR(50)   NOT NULL UNIQUE,
        password       VARCHAR(100)  NOT NULL,
        id_rol         INT           NOT NULL,
        estado         BIT           NOT NULL DEFAULT 1,
        fecha_registro DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT FK_usuario_rol FOREIGN KEY (id_rol) REFERENCES dbo.rol(id_rol)
    );
END
GO

-- 4.1) Foto de perfil del usuario (nombre de archivo dentro de /assets/images/usuarios). Se agrega
--      con ALTER porque la tabla usuario ya pudo haberse creado antes sin esta columna.
IF COL_LENGTH('dbo.usuario', 'foto') IS NULL
BEGIN
    ALTER TABLE dbo.usuario ADD foto VARCHAR(255) NULL;
END
GO

-- 5) Usuario inicial: admin / admin123
--    El hash de abajo es BCrypt real, generado ejecutando Password.main() (no es un valor inventado).
IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE usuario = 'admin')
BEGIN
    INSERT INTO dbo.usuario (nombres, apellidos, dni, email, usuario, password, id_rol, estado)
    SELECT 'Administrador', 'General', '00000000', 'admin@plantillaweb.local', 'admin',
           '$2a$10$LyuFEyOT.8ydZXCQwBI7qu/Tp0/j2t1/fQtL3mZIjmLAZ/adfK36m',
           id_rol, 1
    FROM dbo.rol
    WHERE nombre = 'Administrador';
END
GO

-- 6) Tabla de productos e inventario
IF OBJECT_ID(N'dbo.producto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.producto (
        id                  INT IDENTITY(1,1) PRIMARY KEY,
        codigo              VARCHAR(50)       NOT NULL,
        nombre              VARCHAR(150)      NOT NULL,
        descripcion         VARCHAR(500)      NULL,
        unidad_medida       VARCHAR(20)       NOT NULL,
        precio_compra       DECIMAL(12,2)     NOT NULL,
        precio_venta        DECIMAL(12,2)     NOT NULL,
        stock               INT               NOT NULL,
        stock_minimo        INT               NOT NULL,
        estado              BIT               NOT NULL DEFAULT 1,
        fecha_creacion      DATETIME2         NOT NULL DEFAULT SYSDATETIME(),
        fecha_actualizacion DATETIME2         NULL,
        CONSTRAINT UQ_producto_codigo UNIQUE (codigo),
        CONSTRAINT CK_producto_precio_compra CHECK (precio_compra >= 0),
        CONSTRAINT CK_producto_precio_venta CHECK (precio_venta >= 0),
        CONSTRAINT CK_producto_stock CHECK (stock >= 0),
        CONSTRAINT CK_producto_stock_minimo CHECK (stock_minimo >= 0)
    );

    CREATE NONCLUSTERED INDEX IX_producto_codigo_nombre ON dbo.producto (codigo, nombre) INCLUDE (estado);
END
GO

-- Datos iniciales para el módulo de inventario
IF NOT EXISTS (SELECT 1 FROM dbo.producto)
BEGIN
    INSERT INTO dbo.producto (codigo, nombre, descripcion, unidad_medida, precio_compra, precio_venta, stock, stock_minimo, estado)
    VALUES 
    ('PROD-001', 'Laptop Lenovo ThinkPad T14', 'Intel Core i7 16GB RAM 512GB SSD', 'UND', 3200.00, 4200.00, 15, 5, 1),
    ('PROD-002', 'Monitor Dell UltraSharp 27"', 'Resolución 4K IPS HDMI DisplayPort', 'UND', 1100.00, 1550.00, 8, 3, 1),
    ('PROD-003', 'Teclado Mecánico Logitech MX', 'Switches táctiles silenciosos inalámbrico', 'UND', 280.00, 390.00, 4, 5, 1),
    ('PROD-004', 'Mouse Ergonómico Logitech MX Master 3S', 'Sensor 8K Darkfield Bluetooth', 'UND', 240.00, 340.00, 2, 4, 1),
    ('PROD-005', 'Cable HDMI 2.1 8K Ultra HD (2m)', 'Mallado de nylon con conectores dorados', 'UND', 25.00, 45.00, 0, 10, 1),
    ('PROD-006', 'Disco Sólido Kingston NV2 1TB', 'PCIe 4.0 NVMe M.2 3500MB/s', 'UND', 190.00, 260.00, 25, 8, 1),
    ('PROD-007', 'Memoria RAM Corsair 16GB DDR4', '3200MHz CL16 Vengeance LPX', 'UND', 130.00, 185.00, 0, 5, 1),
    ('PROD-008', 'Impresora Multifuncional Epson EcoTank L3250', 'Sistema continuo Wi-Fi USB', 'UND', 650.00, 850.00, 6, 2, 1);
END
GO

-- =============================================================================
-- MÓDULOS DE ASSISCONTROL (columnas tomadas de los DAO: EstudianteDAO, PersonaDAO,
-- RecursoDAO y RegistroAccesoDAO). Sin estas tablas el sistema falla al entrar al menú.
-- =============================================================================

-- 7) Estudiantes
IF OBJECT_ID(N'dbo.estudiante', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.estudiante (
        id_estudiante  INT IDENTITY(1,1) PRIMARY KEY,
        codigo         VARCHAR(20)   NOT NULL,
        nombre         VARCHAR(100)  NOT NULL,
        apellido       VARCHAR(100)  NOT NULL,
        dni            CHAR(8)       NOT NULL,
        carrera        VARCHAR(100)  NOT NULL,
        semestre       VARCHAR(10)   NOT NULL,
        turno          VARCHAR(20)   NOT NULL,
        estado         BIT           NOT NULL DEFAULT 1,
        estado_matricula VARCHAR(20) NOT NULL CONSTRAINT DF_estudiante_estado_matricula DEFAULT 'PENDIENTE',
        fecha_registro DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT UQ_estudiante_dni UNIQUE (dni),
        CONSTRAINT CK_estudiante_estado_matricula CHECK (estado_matricula IN ('MATRICULADO', 'NO_MATRICULADO', 'PENDIENTE'))
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.estudiante)
BEGIN
    INSERT INTO dbo.estudiante (codigo, nombre, apellido, dni, carrera, semestre, turno) VALUES
    ('EST-0001', 'Anamaria', 'Sanchez Baldeon', '73423141', 'Diseño y Programación Web', 'III', 'Mañana'),
    ('EST-0002', 'Luis', 'Quispe Huaman', '72845120', 'Diseño y Programación Web', 'I', 'Tarde'),
    ('EST-0003', 'Carla', 'Rojas Ticse', '71569832', 'Arquitectura de Plataformas y TI', 'V', 'Noche');
END
GO

-- 8) Personas / visitantes
IF OBJECT_ID(N'dbo.persona', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.persona (
        id_persona     INT IDENTITY(1,1) PRIMARY KEY,
        nombre         VARCHAR(100)  NOT NULL,
        apellido       VARCHAR(100)  NOT NULL,
        dni            CHAR(8)       NOT NULL,
        telefono       VARCHAR(20)   NOT NULL,
        estado         BIT           NOT NULL DEFAULT 1,
        fecha_registro DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT UQ_persona_dni UNIQUE (dni)
    );
END
GO

-- Si la tabla persona ya existía de un script anterior (prueba-usuarios.sql) con otras columnas,
-- se completan las que usa PersonaDAO.
IF COL_LENGTH('dbo.persona', 'telefono') IS NULL
    ALTER TABLE dbo.persona ADD telefono VARCHAR(20) NOT NULL DEFAULT '';
IF COL_LENGTH('dbo.persona', 'estado') IS NULL
    ALTER TABLE dbo.persona ADD estado BIT NOT NULL DEFAULT 1;
IF COL_LENGTH('dbo.persona', 'fecha_registro') IS NULL
    ALTER TABLE dbo.persona ADD fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME();
GO

-- 9) Equipos / recursos
IF OBJECT_ID(N'dbo.recurso', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.recurso (
        id                  INT IDENTITY(1,1) PRIMARY KEY,
        codigo              VARCHAR(50)   NOT NULL,
        nombre              VARCHAR(150)  NOT NULL,
        descripcion         VARCHAR(500)  NULL,
        categoria           VARCHAR(100)  NOT NULL,
        stock               INT           NOT NULL DEFAULT 0,
        estado              BIT           NOT NULL DEFAULT 1,
        fecha_creacion      DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        fecha_actualizacion DATETIME2     NULL,
        CONSTRAINT CK_recurso_stock CHECK (stock >= 0)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.recurso)
BEGIN
    INSERT INTO dbo.recurso (codigo, nombre, descripcion, categoria, stock) VALUES
    ('EQ-001', 'Proyector Epson PowerLite', 'Aula 201', 'Multimedia', 3),
    ('EQ-002', 'Laptop Lenovo ThinkPad', 'Laboratorio de cómputo', 'Cómputo', 10),
    ('EQ-003', 'Lector de código de barras', 'Puerta principal', 'Control de acceso', 0);
END
GO

-- 10) Registro de ingresos / salidas
IF OBJECT_ID(N'dbo.registro_acceso', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.registro_acceso (
        id             INT IDENTITY(1,1) PRIMARY KEY,
        tipo_acceso    VARCHAR(10)   NOT NULL,
        dni_estudiante VARCHAR(20)   NOT NULL,
        observacion    VARCHAR(255)  NULL,
        estado         VARCHAR(15)   NOT NULL DEFAULT 'COMPLETADO',
        id_usuario     INT           NULL,
        fecha_registro DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT CK_registro_acceso_tipo CHECK (tipo_acceso IN ('INGRESO', 'SALIDA')),
        CONSTRAINT CK_registro_acceso_estado CHECK (estado IN ('COMPLETADO', 'ANULADO'))
    );

    CREATE NONCLUSTERED INDEX IX_registro_acceso_fecha ON dbo.registro_acceso (fecha_registro DESC);
END
GO
