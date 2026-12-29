-- ════════════════════════════════════════════════════════════════════
-- RetailPro (Ventas_Tech_DB) — Pre-entrega 5: Consultas con JOINs y UNION ALL
-- Motor: SQL Server (SSMS)
-- ════════════════════════════════════════════════════════════════════

USE Ventas_Tech_DB;
GO

-- Paso previo: si aún no cargaste clientes 6 y 7 ni producto 7, ejecutá esto una sola vez.
-- Si ya existen en tu base, comentá estos INSERT antes de correr.
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
  (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (7, 'Webcam HD', 2, 65.00, 25, 1);
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: cruzar ventas con clientes, productos y categorías para la vista base de Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.nombre                                AS cliente,
    c.ciudad,
    p.nombre_producto                       AS producto,
    cat.nombre_categoria                    AS categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario)        AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta ASC, v.id_venta ASC;
-- Hallazgo: las 10 ventas del período quedan vinculadas a cliente, ciudad, producto y categoría para agrupar o filtrar en Power BI.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron para acciones de CRM.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro ASC;
-- Hallazgo: 2 clientes (Julián Ortiz y Sofía Paz) no registraron compras; CRM debe contactarlos para activar su primera compra.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar productos del catálogo sin ventas para revisión de Producto.
SELECT
    p.nombre_producto       AS producto,
    cat.nombre_categoria    AS categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v        ON p.id_producto  = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo: 1 producto (Webcam HD, Accesorios, $65.00) no tiene ventas; Producto debe evaluar promoción o rotación.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: consolidar ventas de dos bloques con columna literal de canal sin eliminar duplicados.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Online' AS canal
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Presencial' AS canal
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: se comparan los montos totales de 'Online' y 'Presencial' conservando todas las filas de ventas.