-- =============================================================================
-- Script: modulo-productos.sql
-- Creación de la tabla producto, restricciones e índices, y datos iniciales
-- =============================================================================

USE PlantillaWeb;
GO

-- Tabla de productos e inventario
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
