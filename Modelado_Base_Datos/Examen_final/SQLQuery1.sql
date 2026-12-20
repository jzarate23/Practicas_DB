CREATE DATABASE FerroMax;
USE FerroMax;
GO

CREATE TABLE dbo.CATEGORIA (
    idCategoria     INT PRIMARY KEY,
    nombreCategoria NVARCHAR(60) NOT NULL,
    descripcion     NVARCHAR(150) NULL,
    activo          BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.PRODUCTO (
    idProducto     INT PRIMARY KEY,
    nombreProducto NVARCHAR(120) NOT NULL,
    idCategoria    INT NOT NULL REFERENCES dbo.CATEGORIA(idCategoria),
    costo          DECIMAL(12,2) NOT NULL,
    precio         DECIMAL(12,2) NOT NULL,
    stock          INT NOT NULL,
    estado         VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT CK_PRODUCTO_PRECIO CHECK (precio > 0),
    CONSTRAINT CK_PRODUCTO_STOCK  CHECK (stock >= 0),
    CONSTRAINT CK_PRODUCTO_ESTADO CHECK (estado IN ('ACTIVO','DESCONTINUADO'))
);

CREATE TABLE dbo.CLIENTE (
    idCliente     INT PRIMARY KEY,
    nombre        NVARCHAR(60) NOT NULL,
    apellido      NVARCHAR(60) NOT NULL,
    ciudad        NVARCHAR(50) NULL,
    correo        NVARCHAR(120) NOT NULL,
    fechaRegistro DATE NOT NULL,
    segmento      VARCHAR(20) NOT NULL DEFAULT 'Regular',
    CONSTRAINT UQ_CLIENTE_CORREO UNIQUE (correo)
);

CREATE TABLE dbo.EMPLEADO (
    idEmpleado   INT PRIMARY KEY,
    nombre       NVARCHAR(60) NOT NULL,
    apellido     NVARCHAR(60) NOT NULL,
    cargo        VARCHAR(30) NOT NULL,
    fechaIngreso DATE NOT NULL,
    sueldo       DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.PEDIDO (
    idPedido    INT PRIMARY KEY,
    idCliente   INT NOT NULL REFERENCES dbo.CLIENTE(idCliente),
    idEmpleado  INT NOT NULL REFERENCES dbo.EMPLEADO(idEmpleado),
    fechaPedido DATE NOT NULL,
    estado      VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    canal       VARCHAR(20) NOT NULL,
    CONSTRAINT CK_PEDIDO_ESTADO CHECK (estado IN ('Pendiente','Enviado','Entregado','Cancelado'))
);

CREATE TABLE dbo.DETALLE_PEDIDO (
    idDetalle      INT PRIMARY KEY,
    idPedido       INT NOT NULL REFERENCES dbo.PEDIDO(idPedido),
    idProducto     INT NOT NULL REFERENCES dbo.PRODUCTO(idProducto),
    cantidad       INT NOT NULL,
    precioUnitario DECIMAL(12,2) NOT NULL,
    descuento      DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT CK_DETALLE_CANTIDAD CHECK (cantidad > 0)
);
GO

PRINT 'Base FerroMax creada. Ejecuta ahora 02_cargar_datos_FerroMax.sql';

SELECT 'CATEGORIA' AS Tabla, COUNT(*) AS Total FROM dbo.CATEGORIA
UNION ALL SELECT 'PRODUCTO', COUNT(*) FROM dbo.PRODUCTO
UNION ALL SELECT 'CLIENTE', COUNT(*) FROM dbo.CLIENTE
UNION ALL SELECT 'EMPLEADO', COUNT(*) FROM dbo.EMPLEADO
UNION ALL SELECT 'PEDIDO', COUNT(*) FROM dbo.PEDIDO
UNION ALL SELECT 'DETALLE_PEDIDO', COUNT(*) FROM dbo.DETALLE_PEDIDO;

ALTER TABLE dbo.PRODUCTO
ADD CONSTRAINT CK_PRODUCTO_MARGEN CHECK (precio>costo);

ALTER TABLE dbo.PRODUCTO
ADD garantiaMeses INT NULL;
GO

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado)
VALUES (999, N'Prueba Error Precio', 4, 50.00, 30.00, 10, 'ACTIVO');
INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (999, N'Test', N'Duplicado', N'Lima', N'cliente001@tiendaya.pe', GETDATE(), 'Nuevo');