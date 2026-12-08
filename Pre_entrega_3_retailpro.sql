USE master;
GO

IF DB_ID('RetailPro_M3') IS NOT NULL
BEGIN
    ALTER DATABASE RetailPro_M3 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RetailPro_M3;
END
GO

CREATE DATABASE RetailPro_M3;
GO

USE RetailPro_M3;
GO

-- DDL: Creacion de tablas normalizadas (3NF) - RetailPro
CREATE TABLE CATEGORIAS (
    id_categoria INT PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL
);

CREATE TABLE CLIENTES (
    id_cliente INT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    email VARCHAR(120),
    ciudad VARCHAR(80),
    segmento VARCHAR(50),
    fecha_registro DATE
);

CREATE TABLE TERRITORIOS (
    id_territorio INT PRIMARY KEY,
    region VARCHAR(80) NOT NULL,
    pais VARCHAR(80) NOT NULL,
    zona VARCHAR(80)
);

CREATE TABLE PRODUCTOS (
    id_producto INT PRIMARY KEY,
    nombre_producto VARCHAR(120) NOT NULL,
    id_categoria INT NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    costo DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_PRODUCTOS_CATEGORIAS FOREIGN KEY (id_categoria)
        REFERENCES CATEGORIAS(id_categoria)
);

CREATE TABLE VENTAS (
    id_venta INT PRIMARY KEY,
    fecha_venta DATE NOT NULL,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    id_territorio INT NOT NULL,
    cantidad INT NOT NULL,
    total_venta DECIMAL(12, 2) NOT NULL,
    canal VARCHAR(50),
    CONSTRAINT FK_VENTAS_CLIENTES FOREIGN KEY (id_cliente)
        REFERENCES CLIENTES(id_cliente),
    CONSTRAINT FK_VENTAS_PRODUCTOS FOREIGN KEY (id_producto)
        REFERENCES PRODUCTOS(id_producto),
    CONSTRAINT FK_VENTAS_TERRITORIOS FOREIGN KEY (id_territorio)
        REFERENCES TERRITORIOS(id_territorio)
);
GO

-- DML: Carga de datos iniciales
INSERT INTO CATEGORIAS (id_categoria, nombre_categoria)
VALUES
    (1, 'Electronica'),
    (2, 'Hogar'),
    (3, 'Indumentaria'),
    (4, 'Oficina');

INSERT INTO CLIENTES (id_cliente, nombre, email, ciudad, segmento, fecha_registro)
VALUES
    (1, 'Maria Gomez', 'maria@ejemplo.com', 'Cordoba', 'Minorista', '2026-01-15'),
    (2, 'Juan Perez', 'juan@ejemplo.com', 'Rosario', 'Mayorista', '2026-02-10'),
    (3, 'Lucia Fernandez', 'lucia@ejemplo.com', 'Mendoza', 'Minorista', '2026-02-18'),
    (4, 'Carlos Rodriguez', 'carlos@ejemplo.com', 'Buenos Aires', 'Corporativo', '2026-03-01'),
    (5, 'Sofia Martinez', 'sofia@ejemplo.com', 'Salta', 'Minorista', '2026-03-04');

INSERT INTO TERRITORIOS (id_territorio, region, pais, zona)
VALUES
    (1, 'Centro', 'Argentina', 'Interior'),
    (2, 'Litoral', 'Argentina', 'Interior'),
    (3, 'Cuyo', 'Argentina', 'Oeste'),
    (4, 'AMBA', 'Argentina', 'Metropolitana'),
    (5, 'NOA', 'Argentina', 'Norte');

INSERT INTO PRODUCTOS (id_producto, nombre_producto, id_categoria, precio, costo)
VALUES
    (10, 'Auriculares Bluetooth', 1, 25000.00, 15000.00),
    (20, 'Cafetera Electrica', 2, 60000.00, 38000.00),
    (30, 'Campera Impermeable', 3, 45000.00, 26000.00),
    (40, 'Silla Ergonomica', 4, 120000.00, 75000.00),
    (50, 'Monitor 24 Pulgadas', 1, 180000.00, 120000.00);

INSERT INTO VENTAS (id_venta, fecha_venta, id_cliente, id_producto, id_territorio, cantidad, total_venta, canal)
VALUES
    (1001, '2026-03-05', 1, 10, 1, 2, 50000.00, 'Online'),
    (1002, '2026-03-12', 2, 20, 2, 1, 60000.00, 'Tienda'),
    (1003, '2026-03-15', 3, 30, 3, 1, 45000.00, 'Online'),
    (1004, '2026-03-18', 4, 40, 4, 2, 240000.00, 'Corporativo'),
    (1005, '2026-03-21', 5, 10, 5, 1, 25000.00, 'Tienda'),
    (1006, '2026-03-25', 1, 50, 1, 1, 180000.00, 'Online'),
    (1007, '2026-03-28', 2, 30, 2, 3, 135000.00, 'Tienda'),
    (1008, '2026-04-02', 3, 20, 3, 1, 60000.00, 'Online'),
    (1009, '2026-04-06', 4, 50, 4, 2, 360000.00, 'Corporativo'),
    (1010, '2026-04-10', 5, 40, 5, 1, 120000.00, 'Tienda');
GO

-- Consulta de verificacion (devuelve las 10 ventas relacionadas)
SELECT
    v.id_venta,
    v.fecha_venta,
    cl.nombre AS cliente,
    t.region,
    c.nombre_categoria,
    p.nombre_producto,
    v.cantidad,
    v.total_venta,
    v.canal
FROM VENTAS v
INNER JOIN CLIENTES cl ON v.id_cliente = cl.id_cliente
INNER JOIN PRODUCTOS p ON v.id_producto = p.id_producto
INNER JOIN CATEGORIAS c ON p.id_categoria = c.id_categoria
INNER JOIN TERRITORIOS t ON v.id_territorio = t.id_territorio;
GO