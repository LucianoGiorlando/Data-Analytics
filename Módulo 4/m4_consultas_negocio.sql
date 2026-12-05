-- Motor utilizado: MySQL Workbench

USE ventas_tech_db;

-- Consulta 1: Resumen ejecutivo mensual
SELECT 
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(id_venta) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta);


-- Consulta 2: Ranking de productos
SELECT
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC
LIMIT 5;


-- Consulta 3: Clientes recurrentes
SELECT
	id_cliente,
    COUNT(id_venta) AS cantidad_pedidos,
	SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1;


-- Consulta 4: Productos por encima/por debajo del promedio 
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado >= (
            SELECT AVG(total_facturado)
            FROM facturacion_por_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM facturacion_por_producto;


-- Bloque de cierre - 3 hallazgos claves

-- 1. El producto 1 (Laptop Pro 15) lidera la facturación con $3.600 (55,9% del total), 
-- mientras que el producto 2 (Mouse Inalámbrico) lidera en volumen con 13 unidades (44,8%), 
-- pero solo aporta el 5,6%.

-- 2. El 100% de los clientes son recurrentes con exactamente 2 pedidos cada uno, aunque 
-- el gasto total varía casi 5 veces entre el menor ($510) y el mayor ($2.640).

-- 3. El promedio de facturación por producto es de $1.074. Solo 2 de los 6 productos (id 1 y 3) 
-- quedan 'Por encima' y concentran el 76,8% de los ingresos totales ($4.950 de $6.444).
