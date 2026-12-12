-- Seleccionamos todo para visualizar la tabla --

SELECT *
FROM distribucion_mapa;

/*Con la siguiente consulta se corrigen los espacios innecesarios 
y la posible importacion de caracteres extraños en los nombres*/

UPDATE distribucion_mapa
SET ciudad_tienda = TRIM(REGEXP_REPLACE(ciudad_tienda, '[^a-zA-Z0-9 áéíóúÁÉÍÓÚñÑ]', ''));
UPDATE distribucion_mapa
SET proveedor = TRIM(regexP_REPLACE(proveedor, '[^a-zA-Z0-9 áéíóúÁÉÍÓÚñÑ]', ''));

-- Consulta para encontrar palabras en formato CamelCase pegadas (o unidas entre sí) --

SELECT DISTINCT ciudad_tienda
FROM distribucion_mapa
WHERE REGEXP_LIKE(ciudad_tienda,'[a-zñáéíóú][A-ZÑÁÉÍÓÚ]', 'c');

-- Son pocos asi que los voy corrigiendo uno por uno --

UPDATE distribucion_mapa
SET ciudad_tienda = CASE
WHEN ciudad_tienda LIKE 'DonoStIASAn%' THEN 'Donostia San Sebastian'
WHEN ciudad_tienda = 'AlicanteAlacanT' THEN 'Alicante Alacant'
WHEN ciudad_tienda = 'PamplonaIrua' THEN 'Pamplona Iruña'
WHEN ciudad_tienda LIKE 'VitoriaGastEIZ' THEN 'Vitoria Gasteiz'
WHEN ciudad_tienda = 'ElxElche' THEN 'Elche'
WHEN ciudad_tienda LIKE '%PlanaCasteLLO%' THEN 'Castellon de la Plana'
WHEN ciudad_tienda LIKE'Palma de GraN CAnaria' THEN 'Las Palmas de Gran Canaria'
WHEN ciudad_tienda = 'Corua A' THEN 'A Coruña'
WHEN ciudad_tienda LIKE'Logroo' THEN 'Logroño'
ELSE ciudad_tienda 
END;

/* Verificar cada entrada de texto por numero de caracteres y
si hace falta se añaden mas clausulas en la consulta anterior.
Es para una doble verificacion*/

SELECT DISTINCT ciudad_tienda
FROM distribucion_mapa
WHERE ciudad_tienda NOT LIKE '% %'
AND CHAr_length(ciudad_tienda) > 10
ORDER BY CHAR_LENgth(ciudad_tienda) DESC;

-- Se repiten las consultas para la columna de "proveedor" --

SELECT DISTINCT Proveedor
FROM distribucion_mapa
WHERE REGEXP_LIKE(proveedor, '[a-zñáéíóú][A-ZÑÁÉÍÓÚ]', 'c');

SELECT DISTINCT proveedor
FROM distribucion_mapa
WHERE proveedor NOT LIKE '% %'
and char_length(proveedor) > 10
ORDER BY Char_lenGTH(proveedor) DESC;

-- Encontrar nombres o palabras con letras mezcladas --

SELECT DISTINCT ciudad_tienda
FROM distribucion_mapa
WHERE REGEXP_LIKE(ciudad_tienda, '[a-zA-ZñÑ][0-9]|[0-9][a-zA-ZñÑ]');

-- Averiguar formato de cada columna( text, int, fecha, etc) --

DESCRIBE distribucion_mapa;

-- Identificar el tipo de formato fecha y convertir la columna en campo DATETIME --

SELECT DISTINCT fecha_venta 
FROM distribucion_mapa 
LIMIT 15;

-- Probamos la futura conversion a ver si funciona --

SELECT DISTINCT 
    fecha_venta, 
    CHAR_LENGTH(fecha_venta) AS Length
FROM distribucion_mapa 
LIMIT 15;

SELECT fecha_venta, STR_TO_DATE(fecha_venta, '%Y-%m-%d %H:%i:%s') AS fecha_limpia
FROM distribucion_mapa
LIMIT 15;

-- Diagnostico HEX para ver el numero de caracteres el tipo de fecha y el codigo -- 
SELECT 
    fecha_venta,
    CHAR_LENGTH(fecha_venta) AS num_chars,
    HEX(fecha_venta) AS hex_code
FROM distribucion_mapa
WHERE fecha_venta IS NOT NULL
LIMIT 5;

-- Intentamos con la consulta universal --

SELECT 
    fecha_venta,
    CAST(TRIM(fecha_venta) AS DATETIME) AS test_cast
FROM distribucion_mapa
LIMIT 5;

-- Test ok. Se procede al cambio en 2 pasos --

-- Paso 1: Update --

UPDATE distribucion_mapa
SET fecha_venta = CAST( TRIM(fecha_venta) AS DATETIME);

-- Paso 2: Modificar tabla --

ALTER TABLE distribucion_mapa
MODIFY COLUMN fecha_venta DATETIME;

/* Se verifica por ultima vez si el ean y la ref son entidades unicas y 
si corresponden lo son */ 

SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT REF) AS unique_refs,
    COUNT(DISTINCT EAN) AS unique_eans,
    COUNT(DISTINCT REF, EAN) AS unique_ref_ean_pairs
FROM distribucion_mapa;



