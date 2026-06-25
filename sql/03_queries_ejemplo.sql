-- ============================================================
-- QUERIES DE EJEMPLO PARA ANÁLISIS
-- ============================================================

-- 1. Producto más vendido por mes del último año
SELECT * FROM (
    SELECT
        dp.nombre_producto,
        dt.anio, dt.mes,
        SUM(fv.cantidad) as unidades,
        ROW_NUMBER() OVER (PARTITION BY dt.anio, dt.mes ORDER BY SUM(fv.cantidad) DESC) as rn
    FROM fact_ventas fv
    JOIN dim_producto dp ON fv.id_producto = dp.id_producto
    JOIN dim_tiempo dt ON fv.id_fecha = dt.id_fecha
    WHERE dt.fecha >= date('now', '-1 year')
    GROUP BY dp.id_producto, dt.anio, dt.mes
)
WHERE rn = 1;

-- 2. Clientes con mayor recurrencia de compra
SELECT
    dc.nombre || ' ' || dc.apellido AS cliente,
    dc.segmento,
    COUNT(fv.id_venta) AS compras,
    SUM(fv.importe_neto) AS gasto_total,
    ROUND(AVG(fv.importe_neto), 2) AS gasto_promedio,
    COUNT(DISTINCT strftime('%m-%Y', fv.fecha_transaccion)) AS meses_activo
FROM fact_ventas fv
JOIN dim_cliente dc ON fv.id_cliente = dc.id_cliente
GROUP BY dc.id_cliente
ORDER BY compras DESC
LIMIT 20;

-- 3. Rentabilidad por método de pago
SELECT
    fv.metodo_pago,
    COUNT(*) AS transacciones,
    SUM(fv.importe_neto) AS ingresos,
    SUM(fv.costo_total) AS costos,
    ROUND(AVG(fv.descuento * 100), 1) AS descuento_promedio,
    SUM(fv.importe_neto - fv.costo_total) AS ganancia
FROM fact_ventas fv
GROUP BY fv.metodo_pago
ORDER BY ganancia DESC;

-- 4. Análisis de retención por cohorte (mes de primera compra)
WITH primera_compra AS (
    SELECT
        id_cliente,
        MIN(strftime('%Y-%m', fecha_transaccion)) AS cohorte
    FROM fact_ventas
    GROUP BY id_cliente
)
SELECT
    pc.cohorte,
    COUNT(DISTINCT pc.id_cliente) AS clientes_cohorte,
    SUM(fv.importe_neto) AS ingresos_totales,
    ROUND(SUM(fv.importe_neto) / COUNT(DISTINCT pc.id_cliente), 2) AS ingresos_por_cliente
FROM primera_compra pc
JOIN fact_ventas fv ON pc.id_cliente = fv.id_cliente
GROUP BY pc.cohorte
ORDER BY pc.cohorte;

-- 5. Productos con margen superior al 50%
SELECT
    dp.nombre_producto,
    dp.categoria,
    dp.precio_unitario,
    dp.costo_unitario,
    dp.margen_ganancia,
    ROUND(dp.margen_ganancia / dp.precio_unitario * 100, 1) AS margen_pct,
    SUM(fv.cantidad) AS unidades_vendidas
FROM dim_producto dp
JOIN fact_ventas fv ON dp.id_producto = fv.id_producto
WHERE dp.margen_ganancia > dp.precio_unitario * 0.5
GROUP BY dp.id_producto
ORDER BY margen_pct DESC;
