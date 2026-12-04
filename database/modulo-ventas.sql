-- =============================================================================
-- Script: modulo-ventas.sql
-- Creación de las tablas venta y detalle_venta, restricciones e índices
-- =============================================================================

USE PlantillaWeb;
GO

-- Tabla principal de ventas (cabecera)
IF OBJECT_ID(N'dbo.venta', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.venta (
        id                  INT IDENTITY(1,1) PRIMARY KEY,
        numero_comprobante  VARCHAR(20)       NOT NULL,
        tipo_comprobante    VARCHAR(20)       NOT NULL DEFAULT 'BOLETA',  -- BOLETA / FACTURA / TICKET
        cliente_nombre      VARCHAR(150)      NULL,
        cliente_doc         VARCHAR(20)       NULL,
        subtotal            DECIMAL(12,2)     NOT NULL DEFAULT 0,
        igv                 DECIMAL(12,2)     NOT NULL DEFAULT 0,
        total               DECIMAL(12,2)     NOT NULL DEFAULT 0,
        metodo_pago         VARCHAR(20)       NOT NULL DEFAULT 'EFECTIVO', -- EFECTIVO / TARJETA / TRANSFERENCIA
        monto_recibido      DECIMAL(12,2)     NULL,
        vuelto              DECIMAL(12,2)     NULL,
        observacion         VARCHAR(500)      NULL,
        estado              VARCHAR(15)       NOT NULL DEFAULT 'COMPLETADA', -- COMPLETADA / ANULADA
        id_usuario          INT               NOT NULL,
        fecha_venta         DATETIME2         NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT UQ_venta_numero UNIQUE (numero_comprobante),
        CONSTRAINT CK_venta_tipo   CHECK (tipo_comprobante IN ('BOLETA','FACTURA','TICKET')),
        CONSTRAINT CK_venta_pago   CHECK (metodo_pago IN ('EFECTIVO','TARJETA','TRANSFERENCIA')),
        CONSTRAINT CK_venta_estado CHECK (estado IN ('COMPLETADA','ANULADA')),
        CONSTRAINT CK_venta_total  CHECK (total >= 0),
        CONSTRAINT FK_venta_usuario FOREIGN KEY (id_usuario) REFERENCES dbo.usuario(id_usuario)
    );

    CREATE NONCLUSTERED INDEX IX_venta_fecha      ON dbo.venta (fecha_venta DESC);
    CREATE NONCLUSTERED INDEX IX_venta_usuario    ON dbo.venta (id_usuario);
    CREATE NONCLUSTERED INDEX IX_venta_estado     ON dbo.venta (estado);
END
GO

-- Tabla de detalle de venta (ítems por comprobante)
IF OBJECT_ID(N'dbo.detalle_venta', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.detalle_venta (
        id              INT IDENTITY(1,1) PRIMARY KEY,
        id_venta        INT            NOT NULL,
        id_producto     INT            NOT NULL,
        cantidad        INT            NOT NULL,
        precio_unitario DECIMAL(12,2)  NOT NULL,
        descuento       DECIMAL(12,2)  NOT NULL DEFAULT 0,
        subtotal        DECIMAL(12,2)  NOT NULL,
        CONSTRAINT FK_detalle_venta     FOREIGN KEY (id_venta)    REFERENCES dbo.venta(id),
        CONSTRAINT FK_detalle_producto  FOREIGN KEY (id_producto)  REFERENCES dbo.producto(id),
        CONSTRAINT CK_detalle_cantidad  CHECK (cantidad > 0),
        CONSTRAINT CK_detalle_precio    CHECK (precio_unitario >= 0),
        CONSTRAINT CK_detalle_descuento CHECK (descuento >= 0)
    );

    CREATE NONCLUSTERED INDEX IX_detalle_venta    ON dbo.detalle_venta (id_venta);
    CREATE NONCLUSTERED INDEX IX_detalle_producto ON dbo.detalle_venta (id_producto);
END
GO

-- Vista de resumen de ventas del día (útil para el dashboard y el módulo POS)
IF OBJECT_ID(N'dbo.v_resumen_ventas_dia', N'V') IS NOT NULL
    DROP VIEW dbo.v_resumen_ventas_dia;
GO

CREATE VIEW dbo.v_resumen_ventas_dia AS
SELECT
    COUNT(*)                        AS total_tickets,
    ISNULL(SUM(total),       0)     AS total_monto,
    ISNULL(SUM(igv),         0)     AS total_igv,
    ISNULL(SUM(subtotal),    0)     AS total_subtotal
FROM dbo.venta
WHERE estado = 'COMPLETADA'
  AND CAST(fecha_venta AS DATE) = CAST(SYSDATETIME() AS DATE);
GO
