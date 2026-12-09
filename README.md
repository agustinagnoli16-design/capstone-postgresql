# Capstone PostgreSQL — Tienda de artículos deportivos

## Problema de negocio
Identificar clientes valiosos, tendencias de facturación y productos con baja demanda para orientar promociones, retención y planificación de inventario.

## Dataset y modelo
Datos sintéticos creados para la práctica: 6 clientes, 6 productos y 12 pedidos. Cada pedido representa una compra de un único producto. Las relaciones son clientes 1:N pedidos y productos 1:N pedidos. Los importes están expresados en pesos argentinos. Se usan DATE, NUMERIC y claves primarias y foráneas.

## Limpieza
Se detectan precios y fechas nulos. COALESCE recupera el precio de catálogo cuando falta el histórico (1 pedido estimado); si ambos faltan (1 pedido), se excluye de los cálculos monetarios, pero no de los conteos. Un pedido sin fecha se incluye en el gasto por cliente, pero no en las ventas mensuales. No se inventan fechas ni se interpretan precios desconocidos como cero. La vista conserva los datos originales.

## Hallazgos esperados con los datos de ejemplo
- **Clientes:** Ana lidera con $380.000, seguida por Carla ($240.000), Bruno ($190.000), Elena ($140.000, incluyendo una estimación) y Diego ($20.000, con una compra adicional sin precio). Conviene priorizar a Ana en acciones de retención.
- **Facturación mensual:** enero $330.000, febrero $300.000 y marzo $300.000. La caída de enero a febrero es del 9,1%; marzo se mantiene estable. No se puede inferir estacionalidad con solo tres meses.
- **Productos menos vendidos:** Guante (1 unidad), Camiseta (3) y Pelota (3). Zapatillas y Gorra también tienen 3 unidades; el desempate usa el ID. Conviene revisar la demanda del guante antes de reponerlo.
- **Ranking de pedidos:** Futbol lidera con 5 pedidos, seguido de Basket con 4 y Baseball con 3. Conviene priorizar la disponibilidad de artículos de fútbol.
- **Fidelización:** Ana y Bruno tienen 3 compras cada uno; Carla, Diego y Elena tienen 2; Facundo no tiene compras. Una campaña de activación podría enfocarse en Facundo.

Los resultados son ilustrativos, no evidencia de un comercio real. Los ingresos incluyen estimaciones y no equivalen a rentabilidad neta.

## Ejecución en pgAdmin 4
1. Conectarse a la base postgres y ejecutar únicamente CREATE DATABASE capstone_project; de estructura.sql, fuera de una transacción.
2. Actualizar Databases, seleccionar capstone_project y abrir Query Tool.
3. Ejecutar el resto de estructura.sql, desde BEGIN hasta COMMIT, una sola vez en una base nueva.
4. Abrir analisis.sql y ejecutar el archivo completo. Para revisar cada resultado, seleccionar cada SELECT completo (incluido WITH cuando corresponda) y ejecutarlo por separado después de crear la vista.

## Archivos
- estructura.sql: creación y carga.
- analisis.sql: auditoría, limpieza y cinco análisis comentados.
- README.md: contexto, interpretación e instrucciones.
