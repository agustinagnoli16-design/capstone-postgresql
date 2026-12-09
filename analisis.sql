-- 1. Auditoría: identificar faltantes que pueden distorsionar la facturación.
SELECT * FROM productos WHERE precio IS NULL;
SELECT * FROM pedidos WHERE fecha IS NULL OR precio_unitario IS NULL;
-- Limpieza no destructiva: usar precio de catálogo como estimación si falta
-- el precio histórico. Si ambos faltan, conservar NULL y excluir de ingresos.
-- Las fechas desconocidas no se inventan: se excluyen solo del reporte mensual.
CREATE OR REPLACE VIEW pedidos_limpios AS
SELECT pe.id_pedido, pe.id_cliente, pe.id_producto, pe.fecha, pe.cantidad,
       COALESCE(pe.precio_unitario, pr.precio) AS precio_final,
       CASE WHEN pe.precio_unitario IS NOT NULL THEN 'Registrado'
            WHEN pr.precio IS NOT NULL THEN 'Estimado'
            ELSE 'Sin precio' END AS estado_precio
FROM pedidos pe JOIN productos pr ON pr.id_producto = pe.id_producto;
-- Control de calidad: cuantificar estimaciones y faltantes antes de analizar.
SELECT estado_precio, COUNT(*) AS pedidos FROM pedidos_limpios GROUP BY estado_precio;
SELECT COUNT(*) AS pedidos_sin_fecha FROM pedidos_limpios WHERE fecha IS NULL;
-- 2. Top 5: priorizar clientes de mayor gasto para acciones de retención.
SELECT c.nombre, SUM(p.cantidad * p.precio_final) AS gasto_total
FROM clientes c JOIN pedidos_limpios p ON c.id_cliente = p.id_cliente
WHERE p.precio_final IS NOT NULL
GROUP BY c.id_cliente, c.nombre
ORDER BY gasto_total DESC, c.id_cliente LIMIT 5;
-- 3. Ventas mensuales: detectar tendencias y planificar inventario.
SELECT DATE_TRUNC('month', fecha)::DATE AS mes,
       SUM(cantidad * precio_final) AS ingresos
FROM pedidos_limpios WHERE fecha IS NOT NULL AND precio_final IS NOT NULL
GROUP BY 1 ORDER BY 1;
-- 4. Productos menos vendidos: detectar artículos para revisar su promoción.
-- Se incluyen productos sin compras y se cuentan unidades incluso sin precio.
SELECT pr.nombre, COALESCE(SUM(p.cantidad),0) AS unidades
FROM productos pr LEFT JOIN pedidos_limpios p ON pr.id_producto = p.id_producto
GROUP BY pr.id_producto, pr.nombre ORDER BY unidades, pr.id_producto LIMIT 3;
-- 5. Ranking por categoría: asignar recursos según frecuencia de pedidos.
WITH totales AS (
 SELECT pr.categoria, COUNT(p.id_pedido) AS pedidos
 FROM productos pr LEFT JOIN pedidos_limpios p ON pr.id_producto = p.id_producto
 GROUP BY pr.categoria
)
SELECT categoria, pedidos, RANK() OVER (ORDER BY pedidos DESC) AS ranking
FROM totales ORDER BY ranking, categoria;
-- 6. Fidelización: distinguir clientes recurrentes y sin compras para campañas.
SELECT c.nombre, COUNT(p.id_pedido) AS compras,
 CASE WHEN COUNT(p.id_pedido) >= 2 THEN 'Recurrente'
      WHEN COUNT(p.id_pedido) = 1 THEN 'Compra unica'
      ELSE 'Sin compras' END AS segmento
FROM clientes c LEFT JOIN pedidos_limpios p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente, c.nombre ORDER BY compras DESC, c.id_cliente;
