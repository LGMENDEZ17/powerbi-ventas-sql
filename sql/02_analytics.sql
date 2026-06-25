CREATE VIEW IF NOT EXISTS v_kpis_generales AS
SELECT
    COUNT(DISTINCT fv.id_venta) AS total_ventas,
    COUNT(DISTINCT fv.id_cliente) AS total_clientes_activos,
    SUM(fv.importe_neto) AS ingresos_totales,
    SUM(fv.costo_total) AS costos_totales,
    SUM(fv.importe_neto) - SUM(fv.costo_total) AS ganancia_bruta,
    ROUND((SUM(fv.importe_neto) - SUM(fv.costo_total)) / SUM(fv.importe_neto) * 100, 2) AS margen_porcentaje,
    SUM(fv.cantidad) AS unidades_vendidas,
    ROUND(AVG(fv.importe_neto), 2) AS ticket_promedio
FROM fact_ventas fv;

CREATE VIEW IF NOT EXISTS v_ventas_por_dia AS
SELECT
    dt.fecha, dt.anio, dt.nombre_mes, dt.nombre_dia,
    COUNT(fv.id_venta) AS ventas,
    SUM(fv.importe_neto) AS ingresos,
    SUM(fv.cantidad) AS unidades
FROM fact_ventas fv
JOIN dim_tiempo dt ON fv.id_fecha = dt.id_fecha
GROUP BY dt.fecha ORDER BY dt.fecha;

CREATE VIEW IF NOT EXISTS v_top_productos AS
SELECT
    dp.id_producto, dp.nombre_producto, dp.categoria, dp.marca,
    COUNT(fv.id_venta) AS veces_vendido,
    SUM(fv.cantidad) AS unidades_vendidas,
    SUM(fv.importe_neto) AS ingresos_generados,
    ROUND(AVG(fv.importe_neto / fv.cantidad), 2) AS precio_promedio_venta
FROM fact_ventas fv
JOIN dim_producto dp ON fv.id_producto = dp.id_producto
GROUP BY dp.id_producto
ORDER BY ingresos_generados DESC;

CREATE VIEW IF NOT EXISTS v_ventas_por_categoria AS
SELECT
    dp.categoria, dp.subcategoria,
    COUNT(fv.id_venta) AS ventas,
    SUM(fv.importe_neto) AS ingresos,
    SUM(fv.cantidad) AS unidades,
    SUM(fv.importe_neto - fv.costo_total) AS ganancia,
    ROUND(AVG(fv.importe_neto / fv.cantidad), 2) AS precio_promedio
FROM fact_ventas fv
JOIN dim_producto dp ON fv.id_producto = dp.id_producto
GROUP BY dp.categoria, dp.subcategoria
ORDER BY ingresos DESC;

CREATE VIEW IF NOT EXISTS v_ventas_por_segmento AS
SELECT
    dc.segmento,
    COUNT(DISTINCT dc.id_cliente) AS clientes,
    COUNT(fv.id_venta) AS ventas,
    SUM(fv.importe_neto) AS ingresos,
    ROUND(SUM(fv.importe_neto) / COUNT(DISTINCT dc.id_cliente), 2) AS ingresos_por_cliente,
    ROUND(AVG(fv.importe_neto), 2) AS ticket_promedio
FROM fact_ventas fv
JOIN dim_cliente dc ON fv.id_cliente = dc.id_cliente
GROUP BY dc.segmento ORDER BY ingresos DESC;

CREATE VIEW IF NOT EXISTS v_ranking_vendedores AS
SELECT
    dv.nombre || ' ' || dv.apellido AS vendedor,
    dv.sucursal, dv.region,
    COUNT(fv.id_venta) AS ventas_realizadas,
    SUM(fv.importe_neto) AS ingresos_generados,
    SUM(fv.cantidad) AS unidades_vendidas,
    ROUND(SUM(fv.importe_neto) / COUNT(fv.id_venta), 2) AS ticket_promedio,
    RANK() OVER (ORDER BY SUM(fv.importe_neto) DESC) AS ranking
FROM fact_ventas fv
JOIN dim_vendedor dv ON fv.id_vendedor = dv.id_vendedor
GROUP BY dv.id_vendedor
ORDER BY ranking;

CREATE VIEW IF NOT EXISTS v_evolucion_mensual AS
SELECT
    dt.anio, dt.mes, dt.nombre_mes,
    COUNT(fv.id_venta) AS ventas,
    SUM(fv.importe_neto) AS ingresos,
    SUM(fv.costo_total) AS costos,
    SUM(fv.importe_neto) - SUM(fv.costo_total) AS ganancia,
    ROUND((SUM(fv.importe_neto) - SUM(fv.costo_total)) / SUM(fv.importe_neto) * 100, 2) AS margen
FROM fact_ventas fv
JOIN dim_tiempo dt ON fv.id_fecha = dt.id_fecha
GROUP BY dt.anio, dt.mes, dt.nombre_mes
ORDER BY dt.anio, dt.mes;

CREATE VIEW IF NOT EXISTS v_ingresos_geograficos AS
SELECT
    dc.pais, dc.ciudad,
    COUNT(DISTINCT dc.id_cliente) AS clientes,
    COUNT(fv.id_venta) AS ventas,
    SUM(fv.importe_neto) AS ingresos
FROM fact_ventas fv
JOIN dim_cliente dc ON fv.id_cliente = dc.id_cliente
GROUP BY dc.pais, dc.ciudad
ORDER BY ingresos DESC;
