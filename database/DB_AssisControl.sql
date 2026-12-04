-- ============================================================================
-- SCRIPT DEFINITIVO DB_AssisControl (compatible con los DAO del backend Java)
--
-- Las tablas y columnas coinciden EXACTAMENTE con lo que consultan:
--   RolDAO            -> dbo.rol (id_rol, nombre)
--   UsuarioDAO        -> dbo.usuario (nombres, apellidos, dni, email, usuario, password, id_rol, estado, foto...)
--   EstudianteDAO     -> dbo.estudiante (codigo, nombre, apellido, dni, carrera, semestre, turno, estado...)
--   PersonaDAO        -> dbo.persona
--   RecursoDAO        -> dbo.recurso
--   RegistroAccesoDAO -> dbo.registro_acceso
--
-- Usuarios de prueba (contraseña de todos: admin123)
--   Administradora: usuario 73423141
--   Estudiantes   : usuario = su DNI
-- ============================================================================

-- 1. Crear y seleccionar la base de datos
IF DB_ID(N'DB_AssisControl') IS NULL
BEGIN
    CREATE DATABASE DB_AssisControl;
END
GO

USE DB_AssisControl;
GO

-- 2. Login propio de la aplicación (el que usa Conexion.java / db.env)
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

-- 3. Limpieza previa (incluye los objetos del script anterior: vistas y tablas en plural)
IF OBJECT_ID('dbo.registro_acceso', 'V') IS NOT NULL DROP VIEW dbo.registro_acceso;
IF OBJECT_ID('dbo.estudiante', 'V')      IS NOT NULL DROP VIEW dbo.estudiante;
IF OBJECT_ID('dbo.usuario', 'V')         IS NOT NULL DROP VIEW dbo.usuario;

IF OBJECT_ID('dbo.accesos', 'U')         IS NOT NULL DROP TABLE dbo.accesos;
IF OBJECT_ID('dbo.estudiantes', 'U')     IS NOT NULL DROP TABLE dbo.estudiantes;

IF OBJECT_ID('dbo.registro_acceso', 'U') IS NOT NULL DROP TABLE dbo.registro_acceso;
IF OBJECT_ID('dbo.recurso', 'U')         IS NOT NULL DROP TABLE dbo.recurso;
IF OBJECT_ID('dbo.persona', 'U')         IS NOT NULL DROP TABLE dbo.persona;
IF OBJECT_ID('dbo.estudiante', 'U')      IS NOT NULL DROP TABLE dbo.estudiante;
IF OBJECT_ID('dbo.docente', 'U')         IS NOT NULL DROP TABLE dbo.docente;
IF OBJECT_ID('dbo.administrativo', 'U')  IS NOT NULL DROP TABLE dbo.administrativo;

IF OBJECT_ID('dbo.usuarios', 'U')        IS NOT NULL DROP TABLE dbo.usuarios;
IF OBJECT_ID('dbo.roles', 'U')           IS NOT NULL DROP TABLE dbo.roles;
IF OBJECT_ID('dbo.usuario', 'U')         IS NOT NULL DROP TABLE dbo.usuario;
IF OBJECT_ID('dbo.rol', 'U')             IS NOT NULL DROP TABLE dbo.rol;
GO

-- 4. Roles
CREATE TABLE dbo.rol (
    id_rol INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);
GO

-- 5. Usuarios (login del sistema)
CREATE TABLE dbo.usuario (
    id_usuario     INT IDENTITY(1,1) PRIMARY KEY,
    nombres        VARCHAR(100) NOT NULL,
    apellidos      VARCHAR(100) NOT NULL,
    dni            VARCHAR(20)  NOT NULL UNIQUE,
    email          VARCHAR(150) NULL,
    usuario        VARCHAR(50)  NOT NULL UNIQUE,
    password       VARCHAR(100) NOT NULL,
    id_rol         INT          NOT NULL,
    estado         BIT          NOT NULL DEFAULT 1,
    foto           VARCHAR(255) NULL,
    fecha_registro DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_usuario_rol FOREIGN KEY (id_rol) REFERENCES dbo.rol(id_rol)
);
GO

-- 6. Docentes (datos extra de un usuario con rol Docente)
CREATE TABLE dbo.docente (
    id_docente   INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario   INT NOT NULL UNIQUE,
    especialidad VARCHAR(100) NULL,
    CONSTRAINT FK_docente_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_usuario) ON DELETE CASCADE
);
GO

-- 7. Personal administrativo (datos extra de un usuario)
CREATE TABLE dbo.administrativo (
    id_administrativo INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario        INT NOT NULL UNIQUE,
    cargo             VARCHAR(100) NULL,
    CONSTRAINT FK_administrativo_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_usuario) ON DELETE CASCADE
);
GO

-- 8. Estudiantes (módulo Estudiantes; id_usuario es opcional por si el alumno también tiene login)
CREATE TABLE dbo.estudiante (
    id_estudiante  INT IDENTITY(1,1) PRIMARY KEY,
    codigo         VARCHAR(20)  NOT NULL UNIQUE,
    nombre         VARCHAR(100) NOT NULL,
    apellido       VARCHAR(100) NOT NULL,
    dni            VARCHAR(20)  NOT NULL,
    carrera        VARCHAR(100) NOT NULL DEFAULT 'Diseño y Programación Web',
    semestre       VARCHAR(10)  NOT NULL DEFAULT 'IV',
    turno          VARCHAR(20)  NOT NULL DEFAULT 'Diurno',
    estado         BIT          NOT NULL DEFAULT 1,
    estado_matricula VARCHAR(20) NOT NULL CONSTRAINT DF_estudiante_estado_matricula DEFAULT 'PENDIENTE',
    fecha_registro DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    id_usuario     INT          NULL,
    CONSTRAINT UQ_estudiante_dni UNIQUE (dni),
    CONSTRAINT CK_estudiante_estado_matricula CHECK (estado_matricula IN ('MATRICULADO', 'NO_MATRICULADO', 'PENDIENTE')),
    CONSTRAINT FK_estudiante_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_usuario) ON DELETE SET NULL
);
GO

-- 9. Personas / visitantes
CREATE TABLE dbo.persona (
    id_persona     INT IDENTITY(1,1) PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    apellido       VARCHAR(100) NOT NULL,
    dni            VARCHAR(20)  NOT NULL,
    telefono       VARCHAR(20)  NOT NULL DEFAULT '',
    estado         BIT          NOT NULL DEFAULT 1,
    fecha_registro DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_persona_dni UNIQUE (dni)
);
GO

-- 10. Equipos / recursos
CREATE TABLE dbo.recurso (
    id                  INT IDENTITY(1,1) PRIMARY KEY,
    codigo              VARCHAR(50)  NOT NULL,
    nombre              VARCHAR(150) NOT NULL,
    descripcion         VARCHAR(500) NULL,
    categoria           VARCHAR(100) NOT NULL,
    stock               INT          NOT NULL DEFAULT 0,
    estado              BIT          NOT NULL DEFAULT 1,
    fecha_creacion      DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2    NULL,
    CONSTRAINT CK_recurso_stock CHECK (stock >= 0)
);
GO

-- 11. Registro de ingresos / salidas (asistencia)
CREATE TABLE dbo.registro_acceso (
    id             INT IDENTITY(1,1) PRIMARY KEY,
    tipo_acceso    VARCHAR(10)  NOT NULL,
    dni_estudiante VARCHAR(20)  NOT NULL,
    observacion    VARCHAR(255) NULL,
    estado         VARCHAR(15)  NOT NULL DEFAULT 'COMPLETADO',
    id_usuario     INT          NULL,
    fecha_registro DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT CK_registro_acceso_tipo   CHECK (tipo_acceso IN ('INGRESO', 'SALIDA')),
    CONSTRAINT CK_registro_acceso_estado CHECK (estado IN ('COMPLETADO', 'ANULADO')),
    CONSTRAINT FK_registro_acceso_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_usuario)
);
CREATE NONCLUSTERED INDEX IX_registro_acceso_fecha ON dbo.registro_acceso (fecha_registro DESC);
GO

-- 12. Roles base (el nombre 'Administrador' es el que valida Usuario.isAdministrador())
INSERT INTO dbo.rol (nombre) VALUES ('Administrador'), ('Vigilante'), ('Docente'), ('Estudiante');
GO

-- 13. Administradora principal (contraseña: admin123 — hash BCrypt verificado)
DECLARE @hash VARCHAR(100) = '$2a$10$LyuFEyOT.8ydZXCQwBI7qu/Tp0/j2t1/fQtL3mZIjmLAZ/adfK36m';

INSERT INTO dbo.usuario (nombres, apellidos, dni, email, usuario, password, id_rol, estado)
VALUES ('Anamaria', 'Sanchez Baldeon', '73423141', '73423141@institutocajas.edu.pe', '73423141', @hash,
        (SELECT id_rol FROM dbo.rol WHERE nombre = 'Administrador'), 1);

INSERT INTO dbo.administrativo (id_usuario, cargo)
VALUES (SCOPE_IDENTITY(), 'Administradora del Sistema');

-- 14. Estudiantes (usuario con rol Estudiante + ficha en dbo.estudiante)
DECLARE @alumnos TABLE (nombre VARCHAR(100), apellido VARCHAR(100), dni VARCHAR(20), email VARCHAR(150));
INSERT INTO @alumnos VALUES
('Shirley',  'Perez Ramos',      '87654321', 'shirley@institutocajas.edu.pe'),
('Yhenner',  'Alcantara Caja',   '71234567', 'yhenner@institutocajas.edu.pe'),
('Rodrigo',  'Gaspar Aliaga',    '72345678', 'rodrigo@institutocajas.edu.pe'),
('Alexis',   'Felix Cordova',    '73456789', 'alexis@institutocajas.edu.pe'),
('Anthony',  'Flores Castillon', '74567890', 'anthony@institutocajas.edu.pe'),
('Yahana',   'Perez Huaman',     '75678901', 'yahana@institutocajas.edu.pe'),
('Carlos',   'Mendoza Quispe',   '76789012', 'carlos@institutocajas.edu.pe'),
('Maria',    'Torres Rojas',     '77890123', 'maria@institutocajas.edu.pe'),
('Luis',     'Gomez Fernandez',  '78901234', 'luis@institutocajas.edu.pe'),
('Fiorella', 'Espinoza Chavez',  '79012345', 'fiorella@institutocajas.edu.pe');

INSERT INTO dbo.usuario (nombres, apellidos, dni, email, usuario, password, id_rol, estado)
SELECT nombre, apellido, dni, email, dni, @hash,
       (SELECT id_rol FROM dbo.rol WHERE nombre = 'Estudiante'), 1
FROM @alumnos;

INSERT INTO dbo.estudiante (codigo, nombre, apellido, dni, carrera, semestre, turno, id_usuario)
SELECT 'EST-' + a.dni, a.nombre, a.apellido, a.dni, 'Diseño y Programación Web', 'IV', 'Diurno', u.id_usuario
FROM @alumnos a
INNER JOIN dbo.usuario u ON u.dni = a.dni;
GO

-- 15. Equipos de ejemplo
INSERT INTO dbo.recurso (codigo, nombre, descripcion, categoria, stock) VALUES
('EQ-001', 'Proyector Epson PowerLite', 'Aula 201', 'Multimedia', 3),
('EQ-002', 'Laptop Lenovo ThinkPad', 'Laboratorio de cómputo', 'Cómputo', 10),
('EQ-003', 'Lector de código de barras', 'Puerta principal', 'Control de acceso', 0);
GO

-- 16. Consultas de verificación
SELECT e.codigo AS [Código],
       e.nombre + ' ' + e.apellido AS [Estudiante],
       e.dni AS [DNI],
       u.email AS [Correo Institucional],
       e.carrera AS [Carrera],
       e.semestre AS [Semestre],
       e.estado AS [Estado]
FROM dbo.estudiante e
LEFT JOIN dbo.usuario u ON u.id_usuario = e.id_usuario;
GO

SELECT u.usuario, u.nombres, u.apellidos, r.nombre AS rol
FROM dbo.usuario u INNER JOIN dbo.rol r ON r.id_rol = u.id_rol
WHERE u.dni = '73423141';
GO
