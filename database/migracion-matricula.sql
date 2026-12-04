-- La matrícula debe confirmarse desde el panel; los datos históricos quedan pendientes.
IF COL_LENGTH(N'dbo.estudiante', N'estado_matricula') IS NULL
BEGIN
    ALTER TABLE dbo.estudiante
        ADD estado_matricula VARCHAR(20) NOT NULL
            CONSTRAINT DF_estudiante_estado_matricula DEFAULT 'PENDIENTE' WITH VALUES;
END
GO

IF OBJECT_ID(N'dbo.solicitud_matricula', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.solicitud_matricula (
        id_solicitud BIGINT IDENTITY(1,1) PRIMARY KEY,
        codigo_seguimiento CHAR(36) NOT NULL UNIQUE,
        dni CHAR(8) NOT NULL,
        nombre NVARCHAR(100) NOT NULL,
        apellido NVARCHAR(100) NOT NULL,
        programa VARCHAR(100) NOT NULL,
        correo VARCHAR(160) NOT NULL,
        telefono VARCHAR(20) NULL,
        documento_dni_frente VARCHAR(160) NULL,
        documento_dni_reverso VARCHAR(160) NULL,
        documento_carne VARCHAR(160) NULL,
        documento_constancia VARCHAR(160) NULL,
        estado VARCHAR(12) NOT NULL CONSTRAINT DF_solicitud_matricula_estado DEFAULT 'PENDIENTE',
        fecha_solicitud DATETIME2 NOT NULL CONSTRAINT DF_solicitud_matricula_fecha DEFAULT SYSDATETIME(),
        fecha_revision DATETIME2 NULL,
        id_revisor INT NULL,
        observacion_revision NVARCHAR(500) NULL,
        CONSTRAINT CK_solicitud_matricula_estado CHECK (estado IN ('PENDIENTE', 'APROBADA', 'RECHAZADA')),
        CONSTRAINT FK_solicitud_matricula_revisor FOREIGN KEY (id_revisor) REFERENCES dbo.usuario(id_usuario)
    );
END
GO

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.solicitud_matricula') AND name = N'UX_solicitud_matricula_pendiente_dni')
    CREATE UNIQUE INDEX UX_solicitud_matricula_pendiente_dni ON dbo.solicitud_matricula(dni) WHERE estado = 'PENDIENTE';
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.solicitud_matricula') AND name = N'IX_solicitud_matricula_fecha')
    CREATE INDEX IX_solicitud_matricula_fecha ON dbo.solicitud_matricula(fecha_solicitud DESC);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_estudiante_estado_matricula')
BEGIN
    ALTER TABLE dbo.estudiante
        ADD CONSTRAINT CK_estudiante_estado_matricula
        CHECK (estado_matricula IN ('MATRICULADO', 'NO_MATRICULADO', 'PENDIENTE'));
END
GO

-- El registro de accesos también guarda marcaciones de docentes; los registros históricos son estudiantes.
IF COL_LENGTH(N'dbo.registro_acceso', N'tipo_persona') IS NULL
BEGIN
    ALTER TABLE dbo.registro_acceso ADD tipo_persona VARCHAR(12) NOT NULL
        CONSTRAINT DF_registro_acceso_tipo_persona DEFAULT 'ESTUDIANTE' WITH VALUES;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_registro_acceso_tipo_persona')
BEGIN
    ALTER TABLE dbo.registro_acceso ADD CONSTRAINT CK_registro_acceso_tipo_persona
        CHECK (tipo_persona IN ('ESTUDIANTE', 'DOCENTE'));
END
GO
IF OBJECT_ID(N'dbo.docente', N'U') IS NOT NULL
BEGIN
    INSERT INTO dbo.docente(id_usuario)
    SELECT u.id_usuario FROM dbo.usuario u
    INNER JOIN dbo.rol r ON r.id_rol = u.id_rol AND r.nombre = 'Docente'
    LEFT JOIN dbo.docente d ON d.id_usuario = u.id_usuario
    WHERE d.id_docente IS NULL;
END
GO

-- Solicitudes privadas del personal docente: justificaciones, permisos y revisión de marcaciones.
IF OBJECT_ID(N'dbo.solicitud_docente', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.solicitud_docente (
        id_solicitud BIGINT IDENTITY(1,1) PRIMARY KEY,
        id_usuario INT NOT NULL,
        id_marcacion INT NULL,
        tipo VARCHAR(20) NOT NULL,
        fecha_incidencia DATE NOT NULL,
        horas_afectadas NVARCHAR(80) NULL,
        descripcion NVARCHAR(1000) NOT NULL,
        archivo VARCHAR(220) NULL,
        estado VARCHAR(12) NOT NULL CONSTRAINT DF_solicitud_docente_estado DEFAULT 'PENDIENTE',
        respuesta NVARCHAR(500) NULL,
        id_revisor INT NULL,
        fecha_solicitud DATETIME2 NOT NULL CONSTRAINT DF_solicitud_docente_fecha DEFAULT SYSDATETIME(),
        fecha_revision DATETIME2 NULL,
        CONSTRAINT FK_solicitud_docente_usuario FOREIGN KEY(id_usuario) REFERENCES dbo.usuario(id_usuario),
        CONSTRAINT FK_solicitud_docente_revisor FOREIGN KEY(id_revisor) REFERENCES dbo.usuario(id_usuario),
        CONSTRAINT CK_solicitud_docente_tipo CHECK(tipo IN ('DESCARGO_TARDANZA','COMISION_SERVICIO','PAPELETA_SALIDA','LICENCIA_SALUD','OMISION_MARCACION')),
        CONSTRAINT CK_solicitud_docente_estado CHECK(estado IN ('PENDIENTE','APROBADA','RECHAZADA'))
    );
END
GO
IF COL_LENGTH(N'dbo.solicitud_docente',N'horas_afectadas') IS NULL
    ALTER TABLE dbo.solicitud_docente ADD horas_afectadas NVARCHAR(80) NULL;
GO
IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.solicitud_docente') AND name=N'CK_solicitud_docente_tipo')
    ALTER TABLE dbo.solicitud_docente DROP CONSTRAINT CK_solicitud_docente_tipo;
GO
UPDATE dbo.solicitud_docente SET tipo=CASE tipo
    WHEN 'JUSTIFICACION' THEN 'DESCARGO_TARDANZA'
    WHEN 'PERMISO' THEN 'PAPELETA_SALIDA'
    WHEN 'CORRECCION' THEN 'OMISION_MARCACION'
    ELSE tipo END
WHERE tipo IN ('JUSTIFICACION','PERMISO','CORRECCION');
GO
IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.solicitud_docente') AND name=N'CK_solicitud_docente_tipo')
    ALTER TABLE dbo.solicitud_docente ADD CONSTRAINT CK_solicitud_docente_tipo
        CHECK(tipo IN ('DESCARGO_TARDANZA','COMISION_SERVICIO','PAPELETA_SALIDA','LICENCIA_SALUD','OMISION_MARCACION'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.solicitud_docente') AND name=N'IX_solicitud_docente_usuario_fecha')
    CREATE INDEX IX_solicitud_docente_usuario_fecha ON dbo.solicitud_docente(id_usuario,fecha_solicitud DESC);
GO

-- El rol operativo de control de puerta pasa a llamarse Vigilante.
IF EXISTS(SELECT 1 FROM dbo.rol WHERE nombre='Administrativo') AND NOT EXISTS(SELECT 1 FROM dbo.rol WHERE nombre='Vigilante')
    UPDATE dbo.rol SET nombre='Vigilante' WHERE nombre='Administrativo';
GO
IF EXISTS(SELECT 1 FROM dbo.rol WHERE nombre='Administrativo') AND EXISTS(SELECT 1 FROM dbo.rol WHERE nombre='Vigilante')
BEGIN
    UPDATE dbo.usuario SET id_rol=(SELECT id_rol FROM dbo.rol WHERE nombre='Vigilante')
    WHERE id_rol=(SELECT id_rol FROM dbo.rol WHERE nombre='Administrativo');
    DELETE FROM dbo.rol WHERE nombre='Administrativo';
END
GO
IF NOT EXISTS(SELECT 1 FROM dbo.rol WHERE nombre='Vigilante')
    INSERT INTO dbo.rol(nombre) VALUES('Vigilante');
GO

-- Se retiran las tablas de cursos y asistencia en aula; la asistencia del sistema es de ingreso y salida por puerta.
IF OBJECT_ID(N'dbo.asistencia_aula',N'U') IS NOT NULL DROP TABLE dbo.asistencia_aula;
GO
IF OBJECT_ID(N'dbo.unidad_didactica',N'U') IS NOT NULL DROP TABLE dbo.unidad_didactica;
GO

-- Identificador aleatorio del carné: el código de barras nunca contiene el DNI.
IF COL_LENGTH(N'dbo.estudiante',N'codigo_carnet') IS NULL
    ALTER TABLE dbo.estudiante ADD codigo_carnet UNIQUEIDENTIFIER NULL;
GO
UPDATE dbo.estudiante SET codigo_carnet=NEWID() WHERE codigo_carnet IS NULL;
GO
IF NOT EXISTS(SELECT 1 FROM sys.default_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.estudiante') AND name=N'DF_estudiante_codigo_carnet')
    ALTER TABLE dbo.estudiante ADD CONSTRAINT DF_estudiante_codigo_carnet DEFAULT NEWID() FOR codigo_carnet;
GO
ALTER TABLE dbo.estudiante ALTER COLUMN codigo_carnet UNIQUEIDENTIFIER NOT NULL;
GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.estudiante') AND name=N'UX_estudiante_codigo_carnet')
    CREATE UNIQUE INDEX UX_estudiante_codigo_carnet ON dbo.estudiante(codigo_carnet);
GO
