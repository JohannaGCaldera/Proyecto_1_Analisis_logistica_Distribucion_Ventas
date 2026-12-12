USE proyecto_logistica;

-- Calcula cuántos artículos y cuánto dinero total generó por referencia, ordenados de mayor a menor importe.--

CREATE OR REPLACE VIEW dinero_por_referencia AS
SELECT 
COUNT(ean) AS numeros_vendido, 
ref, SUM(precio) AS dinero_total_ventas
FROM distribucion_mapa
WHERE FECHA_VENTA IS NOT NULL
GROUP BY ref
ORDER BY dinero_total_ventas DESC;

-- Comprueba que cada ref tiene un ean unico --

SELECT 
COUNT(DISTINCT( ref)) as numeros, 
ean
FROM distribucion_mapa
GROUP BY ean
HAVING COUNT(DISTINCT (ref)) > 1;

-- Duble check para la consulta anterior utilizando otro metodo --

SELECT 
ean, 
COUNT(DISTINCT Ref) AS ref_count,
MAX(Ref) AS matching_ref
FROM distribucion_mapa
GROUP BY EAN;

-- Ordenar por precio para encontrar los 10 eans y ref mas caros --

CREATE OR REPLACE VIEW productos_mas_caros AS
SELECT 
ref, 
ean, 
MAX(precio) AS Precio_maximo
from distribucion_mapa
GROUP BY ref, ean
ORDER BY precio_maximo DESC
LIMIT 10;

-- Identificar las ciudades relacionadas con la consulta anterior --

SELECT 
ref, 
ean, 
MAX(precio) AS Precio_maximo, 
ciudad_tienda
FROM distribucion_mapa
GROUP BY ref, ean, Ciudad_tienda
ORDER BY precio_maximo DESC
LIMIT 10;

-- Identificar  si existen mas de una venta por ciudad --

CREATE OR REPLACE VIEW Venta_ciudad AS
SELECT 
ref, 
ean, count(*) AS Veces_comprado, 
max(precio) AS Precio_maximo, 
ciudad_tienda
FROM distribucion_mapa
GROUP BY ref, ean, Ciudad_tienda
HAVING veces_comprado > 1
ORDER BY  precio_maximo DESC
LIMIT 10;

-- Identificar los productos mas vendidos --

CREATE OR REPLACE VIEW productos_mas_vendidos AS
SELECT 
count(fecha_venta) AS producto_comprado, 
ean
FROM distribucion_mapa
GROUP BY ean
ORDER BY producto_comprado DESC
LIMIT 1;

-- Identificar maximo de ventas por dia --

CREATE OR REPLACE VIEW maximo_venta_dia AS
SELECT 
DATE(fecha_venta) AS dia,
COUNT(*) AS total_ventas
FROM 
distribucion_mapa
WHERE 
fecha_venta IS NOT NULL
GROUP BY 
DATE(fecha_venta)
HAVING 
COUNT(*) > 1
ORDER BY 
total_ventas DESC
LIMIT 10;

-- Identificar las primeras 10 ciudades top ventas --

CREATE OR REPLACE VIEW diez_top_venta AS
SELECT 
ciudad_tienda, 
count(fecha_venta) AS ventas_total
FROM distribucion_mapa
WHERE Ciudad_tienda IS NOT NULL
and fecha_venta IS NOT NULL
GROUP BY ciudad_tienda
ORDER BY ventas_total DESC
LIMIT 10;

-- Lista de referencias y ean que se han vendido en Madrid --

SELECT 
ean, 
ref, 
COUNT(fecha_venta) AS ventas_total
FROM distribucion_mapa
WHERE Ciudad_tienda = 'Madrid'
and fecha_venta IS NOT NULL
GROUP BY ean, ref;

-- Lista de proveedores y ean distintos que tienen en activo en la base de datos --

SELECT 
COUNT(DISTINCT(ean)) AS no_productos_por_proveedor, 
proveedor
FROM distribucion_mapa
WHERE Proveedor IS NOT NULL
GROUP BY Proveedor
ORDER BY no_productos_por_proveedor DESC ;

-- Listar proveedores y ean distintos mas unidades vendidas por cada proveedor --

SELECT 
COUNT(DISTINCT(ean)) AS no_productos_por_proveedor, 
proveedor, 
COUNT(fecha_venta) AS ventas_totales_proveedor
FROM distribucion_mapa
WHERE Proveedor IS NOT NULL
GROUP BY Proveedor
ORDER BY no_productos_por_proveedor DESC ;

/* Ticket medio por ciudad (Superando el promedio global). Muestra las ciudades cuya facturación media por venta 
sea superior al ticket medio de toda España.*/

CREATE OR REPLACE VIEW Promedio_ciudad AS
WITH Prometido_global AS
(
SELECT
AVG(precio) AS Media_global
FROM distribucion_mapa
)
SELECT 
ciudad_tienda,
AVG(precio)
FROM distribucion_mapa
CROSS JOIN prometido_global
GROUP BY ciudad_tienda, media_global
HAVING AVG(precio)> media_global;
    
/* A la misma estructura se le añade orden visual, aproximacion a dos decimales y se identifican
    correctamente las columnas */
    
WITH Prometido_global AS
(
SELECT
AVG(precio) AS Media_global
FROM distribucion_mapa
WHERE precio IS NOT NULL
)
SELECT 
ciudad_tienda, 
ROUND(AVG(precio), 2) AS media_ciudad
FROM distribucion_mapa
CROSS JOIN prometido_global
GROUP BY ciudad_tienda, media_global
HAVING AVG(precio)> media_global
ORDER BY AVG(precio) DESC;

/* El proveedor líder de cada ciudad. Obtén una tabla con cada Ciudad_tienda y el Proveedor que más dinero ha 
facturado en esa ciudad en concreto*/

    CREATE OR REPLACE VIEW Proveedor_lider AS
WITH ranking AS
(
SELECT 
Ciudad_tienda,
Proveedor,
SUM(Precio) AS total_facturado,
RANK() OVER (
        PARTITION BY Ciudad_tienda   
        ORDER BY SUM(Precio) DESC   
    ) AS puesto
FROM 
distribucion_mapa
GROUP BY 
Ciudad_tienda, 
Proveedor
    )
SELECT
Ciudad_tienda, 
proveedor,
total_facturado
FROM ranking
WHERE puesto =1
ORDER BY total_facturado DESC;
    
/* Comparativa interanual (2025 vs 2026) por mes: Muestra para cada mes 
(enero a diciembre) cuánto se facturó en 2025 al lado de cuánto se facturó en 2026 en columnas separadas.*/

    CREATE OR REPLACE VIEW Comparativa_inetranual AS
SELECT MONTH(fecha_venta) AS mes,
ROUND(SUM(CASE
		WHEN YEAR(fecha_venta)=2025 THEN precio
        ELSE 0
	END), 2) AS venta_2025,
   ROUND(SUM(CASE
		WHEN YEAR(fecha_venta)=2026 THEN precio
        ELSE 0
	END), 2) AS venta_2026
FROM distribucion_mapa
WHERE fecha_venta IS NOT NULL
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

/*Pareto de proveedores (Top 20% de ingresos): Calcula el ingreso acumulado mes a mes o proveedor a proveedor
 ordenado de mayor a menor facturación para ver quiénes suman  los primeros 5.000 € de ventas. */
 
 CREATE OR REPLACE VIEW Pareto_proveedores AS
 WITH ventas_proveedor AS
( 
 SELECT
 proveedor,
 ROUND(SUM(precio), 2) AS ingreso_total
 FROM distribucion_mapa
 WHERE fecha_venta IS NOT NULL
 AND proveedor IS NOT NULL
 GROUP BY Proveedor
 )
 SELECT 
 proveedor, 
 ingreso_total,
 ROUND(SUM(ingreso_total) OVER (ORDER BY ingreso_total DESC, proveedor ASC), 2) 
 AS acumulado
 FROM ventas_proveedor
 ORDER BY ingreso_total DESC;
 
 /*Análisis por día de la semana: Descubre qué día de la semana (lunes, martes, etc.) se registran más ventas y cuál tiene el precio 
 medio de compra más alto.*/
 
 CREATE OR REPLACE VIEW Analisis_dias_semana AS
SELECT 
COUNT(*) ventas_totales, 
DAYNAME(fecha_venta) AS dia_semana, 
ROUND(avg(precio), 2) AS medio,
RANK() OVER(ORDER BY COUNT(*) DESC) volumen
FROM distribucion_mapa
WHERE fecha_venta IS NOT NULL
GROUP BY dia_semana
ORDER BY medio DESC;

/*Variación de precios por referencia (EAN): Encuentra si existe algún EAN
 que se haya vendido a precios distintos en diferentes momentos o ciudades,
 mostrando su precio mínimo, su precio máximo y la diferencia entre ambos */
 
 CREATE OR REPLACE VIEW Variacion_precio_referencia AS
 SELECT 
ean, 
MAX(precio), 
MIN(precio), 
ROUND(MAX(precio)-MIN(precio), 2) AS diferencia
FROM distribucion_mapa
WHERE Precio IS NOT NULL
GROUP BY ean
HAVING MIN(Precio) <> MAX(Precio);
 
 /*Días récord por ciudad: Para cada ciudad, encuentra
 cuál fue la fecha exacta (DATE(Fecha_venta)) en la que 
 consiguió su mayor facturación diaria.*/
 CREATE OR REPLACE VIEW dias_record AS
WITH temp AS
(
SELECT 
ciudad_tienda, 
DATE(fecha_venta) AS fecha, 
SUM(precio) AS total_dia
FROM distribucion_mapa
GROUP BY Ciudad_tienda, fecha
),
ranking AS
(
SELECT
ciudad_tienda, 
fecha, 
total_dia,
RANK() OVER (PARTITION BY ciudad_tienda
				ORDER BY total_dia DESC) AS puesto
FROM temp
)
SELECT 
ciudad_tienda,
fecha,
total_dia
FROM ranking
WHERE puesto = 1
ORDER BY total_dia DESC;

/*Análisis de Concentración de Catálogo (Regla 80/20 por Proveedor)
Requisito de negocio: "Queremos negociar mejores tarifas con nuestros proveedores clave. 
Muéstrame los proveedores cuya facturación individual  supere en al menos un 50% 
a la facturación media de todos los proveedores, indicando cuánto facturan y qué porcentaje representan sobre el total de ingresos
de la empresa." */

 CREATE OR REPLACE VIEW analisis_regla8020_proveedor AS
 WITH ventas_proveedor as
 (
SELECT 
proveedor, 
sum(precio) as sumas
FROM distribucion_mapa
GROUP BY Proveedor
),
metricas as
(
SELECT proveedor, sumas,
AVG(sumas) OVER() as media_global,
sum(sumas) OVER() as total_empresa
FROM ventas_proveedor
WHERE proveedor IS NOT NULL
)
SELECT 
proveedor,
ROUND(sumas, 2) AS facturacion_proveedor,
ROUND((sumas * 100.0) / total_empresa, 2) AS porcentaje_total
FROM 
metricas
WHERE 
sumas >= media_global * 1.5
ORDER BY 
facturacion_proveedor DESC;



