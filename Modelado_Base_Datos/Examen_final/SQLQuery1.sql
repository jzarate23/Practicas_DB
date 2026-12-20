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

--fase 01--
ALTER TABLE dbo.PRODUCTO
ADD CONSTRAINT CK_PRODUCTO_MARGEN CHECK (precio>costo);

ALTER TABLE dbo.PRODUCTO
ADD garantiaMeses INT NULL;
GO

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado)
VALUES (999, N'Prueba Error Precio', 4, 50.00, 30.00, 10, 'ACTIVO');
INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (999, N'Test', N'Duplicado', N'Lima', N'cliente001@tiendaya.pe', GETDATE(), 'Nuevo');


--fase 02--
INSERT INTO dbo.CATEGORIA(idCategoria,nombreCategoria,descripcion,activo)
VALUES (16,N'Herramientas electricas',N'Talasros,Amoladoras y sierras', 1);

INSERT INTO dbo.PRODUCTO(idProducto,nombreProducto,idCategoria,costo,precio,stock,estado,garantiaMeses)
VALUES
(46, N'Taladro Percutor 650W', 16, 120.00, 189.90, 15, 'ACTIVO', 12),
(47, N'Amoladora Angular 4.5"', 16, 95.00, 149.90, 20, 'ACTIVO', 12),
(48, N'Sierra Circular 7.25"', 16, 180.00, 279.90, 8, 'ACTIVO', 18),
(49, N'Atornillador Inalámbrico 12V', 16, 110.00, 169.90, 12, 'ACTIVO', 12),
(50, N'Lijadora Orbital 250W', 16, 85.00, 134.90, 10, 'ACTIVO', 12);

select *from dbo.CATEGORIA WHERE idCategoria=16;
SELECT *FROM dbo.PRODUCTO WHERE idProducto BETWEEN 46 AND 50;

SELECT idProducto, nombreProducto,stock
FROM dbo.PRODUCTO
WHERE idProducto IN (46,47,48);

--simular ventas--
UPDATE dbo.PRODUCTO SET stock = stock - 3 WHERE idProducto = 46;
UPDATE dbo.PRODUCTO SET stock = stock - 5 WHERE idProducto = 47;
UPDATE dbo.PRODUCTO SET stock = stock - 2 WHERE idProducto = 48;

SELECT idProducto,nombreProducto,stock
FROM dbo.PRODUCTO
WHERE idProducto IN (46,47,48);

--prueba
SELECT idCliente, nombre, apellido, LEN(nombre) AS LargoNombre
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);
--correccion de espacios
UPDATE dbo.CLIENTE
SET nombre = LTRIM(RTRIM(nombre)),
    apellido = LTRIM(RTRIM(apellido))
WHERE idCliente IN (7, 23);

SELECT idCliente, nombre, apellido, LEN(nombre) AS LargoNombre
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);

--prueba cliente y pedido real
INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, garantiaMeses)
VALUES (998, N'Producto Temporal Prueba', 16, 10.00, 20.00, 5, 'ACTIVO', 6);

SELECT * FROM dbo.PRODUCTO WHERE idProducto = 998;

DELETE FROM dbo.PRODUCTO WHERE idProducto = 998;

SELECT * FROM dbo.PRODUCTO WHERE idProducto = 998;

--fase 03
SELECT idProducto, nombreProducto, idCategoria, precio, stock, estado
FROM dbo.PRODUCTO
WHERE estado = 'ACTIVO' AND (stock <= 10 OR idCategoria = 16)
ORDER BY stock ASC;

SELECT idProducto, nombreProducto, idCategoria, costo, precio, stock
FROM dbo.PRODUCTO
WHERE idCategoria IN (4, 16)                     --Ferretería 16= Herramientas Eléctricas
ORDER BY idCategoria, precio DESC;

SELECT idProducto, nombreProducto, precio, stock
FROM dbo.PRODUCTO
WHERE precio BETWEEN 100.00 AND 200.00
ORDER BY precio ASC;

SELECT idProducto, nombreProducto, idCategoria, precio, stock
FROM dbo.PRODUCTO
WHERE nombreProducto LIKE N'%Taladro%'
   OR nombreProducto LIKE N'%Amoladora%'
   OR nombreProducto LIKE N'%Sierra%'
   OR nombreProducto LIKE N'%Ferr%';

SELECT idProducto,
       nombreProducto,
       precio,
       CASE
           WHEN precio < 50.00 THEN 'ECONOMICO'
           WHEN precio BETWEEN 50.00 AND 180.00 THEN 'MEDIO'
           ELSE 'PREMIUM'
       END AS segmentoPrecio
FROM dbo.PRODUCTO
ORDER BY precio DESC;

--fase 04
SELECT p.idProducto,
       p.nombreProducto,
       c.nombreCategoria,
       dp.cantidad,
       dp.precioUnitario,
       (dp.cantidad * dp.precioUnitario) AS subtotalLinea
FROM dbo.PRODUCTO p
INNER JOIN dbo.CATEGORIA c ON p.idCategoria = c.idCategoria
INNER JOIN dbo.DETALLE_PEDIDO dp ON p.idProducto = dp.idProducto
ORDER BY subtotalLinea DESC;

SELECT c.idCliente,
       c.nombre,
       c.apellido,
       c.ciudad,
       p.idPedido,
       p.fechaPedido,
       p.estado
FROM dbo.CLIENTE c
LEFT JOIN dbo.PEDIDO p ON c.idCliente = p.idCliente
ORDER BY c.idCliente ASC;

SELECT c.idCategoria,
       c.nombreCategoria,
       p.idProducto,
       p.nombreProducto,
       p.stock
FROM dbo.CATEGORIA c
LEFT JOIN dbo.PRODUCTO p ON c.idCategoria = p.idCategoria
ORDER BY c.idCategoria ASC;

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT idDetalle, idPedido, idProducto, cantidad, precioUnitario
FROM dbo.DETALLE_PEDIDO
WHERE idProducto = 10;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--fase 05

SELECT c.idCliente,
c.nombre,
c.apellido,
c.ciudad,
c.correo
FROM dbo.CLIENTE c
WHERE EXISTS (
    SELECT 1
    FROM dbo.PEDIDO p
    WHERE p.idCliente = c.idCliente
      AND p.estado = 'ENTREGADO'
)
ORDER BY c.idCliente ASC;

SELECT pr.idProducto,
       pr.nombreProducto,
       pr.precio,
       pr.stock,
       pr.estado
FROM dbo.PRODUCTO pr
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DETALLE_PEDIDO dp
    INNER JOIN dbo.PEDIDO p ON dp.idPedido = p.idPedido
    WHERE dp.idProducto = pr.idProducto
      AND p.fechaPedido >= DATEADD(DAY, -90, GETDATE())
)
ORDER BY pr.stock DESC;

SELECT idCliente,
       CONCAT(UPPER(LTRIM(RTRIM(nombre))), ' ', UPPER(LTRIM(RTRIM(apellido)))) AS nombreCompletoNormalizado,
       correo,
       ciudad
FROM dbo.CLIENTE
ORDER BY idCliente ASC;

SELECT p.idPedido,
       p.idCliente,
       p.fechaPedido AS fechaOriginal,
       CONVERT(VARCHAR(10), p.fechaPedido, 103) AS fechaFormatoPeru,
       p.estado
FROM dbo.PEDIDO p
ORDER BY p.fechaPedido DESC;

--fase 06
CREATE OR ALTER VIEW dbo.vw_FerroMax
AS
SELECT
    p.idPedido,
    CONVERT(VARCHAR(10), p.fechaPedido, 103) AS fechaPedidoFormato,
    p.fechaPedido,
    p.estado AS estadoPedido,
    c.idCliente,
    CONCAT(UPPER(LTRIM(RTRIM(c.nombre))), ' ', UPPER(LTRIM(RTRIM(c.apellido)))) AS clienteNombre,
    c.ciudad AS ciudadCliente,
    pr.idProducto,
    pr.nombreProducto,
    cat.nombreCategoria,
    pr.garantiaMeses,
    dp.cantidad,
    dp.precioUnitario,
    (dp.cantidad * dp.precioUnitario) AS totalLinea
FROM dbo.PEDIDO p
INNER JOIN dbo.CLIENTE c ON p.idCliente = c.idCliente
INNER JOIN dbo.DETALLE_PEDIDO dp ON p.idPedido = dp.idPedido
INNER JOIN dbo.PRODUCTO pr ON dp.idProducto = pr.idProducto
INNER JOIN dbo.CATEGORIA cat ON pr.idCategoria = cat.idCategoria;
GO

SELECT TOP 20 *
FROM dbo.vw_FerroMax
ORDER BY idPedido DESC;

