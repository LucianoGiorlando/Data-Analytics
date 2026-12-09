-- Motor utilizado: MySQL

USE ventas_tech_db;

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: obtener un listado completo de cada venta con datos de cliente, producto, categoría e importe total para un posterior análisis.
SELECT
	v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS venta_total
FROM ventas AS v
INNER JOIN clientes AS c
	ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
	ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
	ON p.id_categoria = cat.id_categoria
ORDER BY v.id_venta;
-- Hallazgo: Se observan 10 ventas, donde cada cliente realizó 2 compras y María López registra el mayor importe en una sola operación ($2400).


-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados sin compras para que el área de CRM pueda accionar e incentivar su primera compra.

-- 1. Ejecución inicial sobre los datos originales de la base
SELECT 
	c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
	ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: La consulta devuelve 0 filas. Con los datos originales de la base, todos los clientes registraron al menos una compra.

-- 2. Alta de un cliente nuevo sin compras para demostrar el comportamiento del LEFT JOIN
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
VALUES
	(6, 'Luciano Giorlando', 'luciano@mail.com', 'Mendoza', '2024-05-02');
    
-- 3. Re-ejecución de la consulta tras la inserción
SELECT 
	c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
	ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo (tras el INSERT): Se detectó 1 cliente sin registros de compra (Luciano Giorlando), por lo que al contar con su email el área de CRM puede enviarle un contacto directo o incentivo para concretar su primera compra.


-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos sin ventas para que el área de Producto evalúe su desempeño comercial.

-- 1. Ejecución inicial sobre los datos originales de la base
SELECT
	p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat
	ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v
	ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo: La consulta devuelve 0 filas. Con los datos originales de la base, todos los productos registraron al menos una compra.

-- 2. Alta de un producto nuevo sin ventas para demostrar el comportamiento del LEFT JOIN
INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
VALUES
	(7, 'Memoria RAM 16 gb', 4, 250.00, 25, 1);

-- 3. Re-ejecución de la consulta tras la inserción
SELECT
	p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat
	ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v
	ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo (tras el INSERT): Se detectó 1 producto sin ventas (Memoria RAM 16 gb), por lo que el área de Producto puede revisar su posicionamiento, precio o rotación inicial.


-- Consulta 4: Consolidado por periodo (UNION ALL)
-- Propósito: comparar las ventas totales entre la semana 1 y la semana 2 para evaluar la evolución comercial del período.
SELECT
	periodo,
    SUM(total) AS total_ventas
FROM(
	SELECT
		cantidad * precio_unitario AS total,
		'Primera semana' AS periodo
	FROM ventas
	WHERE fecha_venta <= '2024-03-10'

	UNION ALL

	SELECT
		cantidad * precio_unitario AS total,
		'Segunda semana' AS periodo
	FROM ventas
	WHERE fecha_venta >= '2024-03-11'
) AS ventas_periodo
GROUP BY periodo;
-- Hallazgo: La primera semana concentró el mayor volumen de facturación ($3620 vs $2824 de la semana 2) a pesar de haberse registrado la misma cantidad de ventas.