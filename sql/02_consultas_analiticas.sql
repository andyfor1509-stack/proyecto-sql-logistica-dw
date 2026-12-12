USE logistica_dw_db;
SHOW TABLES;

USE logistica_dw_db;

-- 1. KPI General: Porcentaje de entregas a tiempo (OTIF) vs. con retraso
SELECT
    COUNT(*) AS total_envios,
    SUM(CASE WHEN te.fecha <= tp.fecha THEN 1 ELSE 0 END) AS entregas_a_tiempo,
    SUM(CASE WHEN te.fecha > tp.fecha THEN 1 ELSE 0 END) AS entregas_retrasadas,
    ROUND(
        SUM(CASE WHEN te.fecha <= tp.fecha THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS porcentaje_cumplimiento,
    ROUND(
        AVG(GREATEST(DATEDIFF(te.fecha, tp.fecha), 0)),
        2
    ) AS dias_retraso_promedio
FROM fact_entregas f
JOIN dim_tiempo tp ON f.id_tiempo_prometida = tp.id_tiempo
JOIN dim_tiempo te ON f.id_tiempo_entrega = te.id_tiempo;

-- 2. Desempeño por transportista: cumplimiento, retraso promedio y costo medio
SELECT
    tr.nombre_transportista,
    COUNT(*) AS total_envios,
    ROUND(
        SUM(CASE WHEN te.fecha <= tp.fecha THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS tasa_cumplimiento_pct,
    ROUND(AVG(DATEDIFF(te.fecha, td.fecha)), 2) AS tiempo_transito_promedio_dias,
    ROUND(AVG(f.costo_envio), 0) AS costo_envio_promedio_cop
FROM fact_entregas f
JOIN dim_transportista tr ON f.id_transportista = tr.id_transportista
JOIN dim_tiempo td ON f.id_tiempo_despacho = td.id_tiempo
JOIN dim_tiempo tp ON f.id_tiempo_prometida = tp.id_tiempo
JOIN dim_tiempo te ON f.id_tiempo_entrega = te.id_tiempo
GROUP BY tr.nombre_transportista
ORDER BY tasa_cumplimiento_pct DESC;

-- 3. Análisis regional y por ciudad: volumen, ingresos por flete y tasa de retraso
SELECT
    u.region,
    u.ciudad_destino,
    COUNT(*) AS total_envios,
    SUM(f.costo_envio) AS ingresos_flete_cop,
    ROUND(
        SUM(CASE WHEN te.fecha > tp.fecha THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS tasa_retraso_pct
FROM fact_entregas f
JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
JOIN dim_tiempo tp ON f.id_tiempo_prometida = tp.id_tiempo
JOIN dim_tiempo te ON f.id_tiempo_entrega = te.id_tiempo
GROUP BY u.region, u.ciudad_destino
ORDER BY u.region, total_envios DESC;

-- 4. Ranking de categorías por valor declarado dentro de cada región (CTE + Window Function)
WITH resumen_categoria_region AS (
    SELECT
        u.region,
        f.categoria_producto,
        COUNT(*) AS cantidad_envios,
        SUM(f.valor_declarado) AS total_valor_declarado,
        ROUND(AVG(f.peso_kg), 2) AS peso_promedio_kg
    FROM fact_entregas f
    JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
    GROUP BY u.region, f.categoria_producto
)
SELECT
    region,
    categoria_producto,
    cantidad_envios,
    total_valor_declarado,
    peso_promedio_kg,
    RANK() OVER (PARTITION BY region ORDER BY total_valor_declarado DESC) AS ranking_region
FROM resumen_categoria_region
ORDER BY region, ranking_region;

-- 5. Vista ejecutiva consolidada para conectar a Power BI o Excel
CREATE OR REPLACE VIEW vw_resumen_logistica AS
SELECT
    f.id_envio,
    td.fecha AS fecha_despacho,
    td.anio,
    td.mes,
    td.nombre_mes,
    td.trimestre,
    tp.fecha AS fecha_prometida,
    te.fecha AS fecha_entrega,
    DATEDIFF(te.fecha, td.fecha) AS dias_transito,
    DATEDIFF(te.fecha, tp.fecha) AS diferencia_promesa_dias,
    CASE
        WHEN te.fecha <= tp.fecha THEN 'A tiempo'
        ELSE 'Retrasado'
    END AS estado_entrega,
    u.region,
    u.ciudad_destino,
    tr.nombre_transportista,
    f.categoria_producto,
    f.peso_kg,
    f.valor_declarado,
    f.costo_envio
FROM fact_entregas f
JOIN dim_tiempo td ON f.id_tiempo_despacho = td.id_tiempo
JOIN dim_tiempo tp ON f.id_tiempo_prometida = tp.id_tiempo
JOIN dim_tiempo te ON f.id_tiempo_entrega = te.id_tiempo
JOIN dim_ubicacion u ON f.id_ubicacion = u.id_ubicacion
JOIN dim_transportista tr ON f.id_transportista = tr.id_transportista;