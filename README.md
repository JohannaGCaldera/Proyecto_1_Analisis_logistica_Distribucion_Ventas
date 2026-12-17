# Análisis de Logística y Distribución de Ventas

En este proyecto se limpian datos brutos para poder responder posteriormente a preguntas específicas de análisis logístico, distribución comercial y gestión de ventas, utilizando **SQL** y **Power BI**

## Resumen Ejecutivo

El proyecto transforma registros sin procesar de ventas y distribución en información estratégica necesaria para la toma de decisiones. Se reestructuran los datos y se limpian las tablas mediante SQL (distribucion_mapa_limpio.csv representa el achivo de datos ya limpio). Se ha trabajado a base de preguntas preestablecidas facilitadas por parte de los responsables del negocio, siguiendo una estructura que combina vistas analíticas en SQL y su conexión a un panel interactivo de Power BI. A través de este flujo se han evaluado motores de ingresos, mercados y ventas, crecimiento interanual (2025 - 2026) y dependencia de proveedores.

## Vista Previa del Dashboard

### 1. Análisis sobre Ventas
![Análisis sobre Ventas](powerbi/Analisis_venta_Final.png)

* **Contraste Interanual (2025 vs. 2026):** Evolución de la facturación total (`15,42 mil €` en 2025 frente a `11,54 mil €` en 2026, con una variación del `-25 %`), incorporando botones interactivos para alternar entre la comparativa mensual en euros y la diferencia porcentual YoY (destacando **agosto** como único mes con crecimiento positivo).
* **Estacionalidad y Ritmo Semanal:** Comparativa de volumen de operaciones frente a ticket promedio por día de la semana (liderado por **jueves** con 164 ventas y `31,0 €` de promedio) y análisis histórico de días récord con navegación jerárquica (*Año → Trimestre → Mes → Día*) y *tooltips* personalizados por ciudad.
* **Liderazgo Regional:** Ranking de las **10 ciudades con mayor volumen de operaciones**, encabezado por **Madrid**, **Las Palmas de Gran Canaria** y **Málaga**.

### 2. Análisis de Proveedores y Concentración
![Análisis de Proveedores](powerbi/Analisis_Venta_Proveedor_Final.png)

* **Curva de Pareto de Proveedores:** Gráfico combinado de columnas y línea acumulada para evaluar la concentración de ingresos sobre el total del catálogo y detectar la dependencia comercial.
* **Liderazgo por Plaza:** Matriz detallada con el proveedor número uno en facturación dentro de cada ciudad (sumando `8.366,86 €` entre los líderes regionales), destacando **Logroño** (*Quamba*, `399,99 €`), **Murcia** (*Realbuzz*, `369,98 €`), **Madrid** (*Digitube*, `359,99 €`) y **Málaga** (*Tagpad*, `349,99 €`).

## Preguntas de Negocio Contestadas

El flujo de datos en SQL (`Analisis\_distribucion\_mapa.sql`) construye vistas modulares para responder a preguntas operativas y comerciales clave:

1. **¿Cómo ha evolucionado nuestra facturación mensual en 2026 en comparación con 2025, y en qué meses estamos creciendo o cayendo?**
2. **¿Qué días de la semana concentran el mayor volumen de transacciones y en cuáles conseguimos un ticket medio más alto?**
3. **¿Cuáles fueron los picos históricos de venta diaria y qué ciudades impulsaron esos días récord?**
4. **¿Qué proveedores concentran el 80 % de nuestros ingresos (Análisis de Pareto) y de cuáles dependemos excesivamente?**
5. **¿Quién es el proveedor líder en facturación dentro de cada ciudad y cómo se reparte la cuota de mercado local?**
6. **¿Cómo se comportan los máximos de venta anual en la comparativa 2025-2026?**
7. **¿Qué ciudades lideran el volumen de ventas?**

## Stack Tecnológico

* **Base de Datos y Consultas:** MySQL / SQL (Vistas, CTEs, Funciones de ventana: `RANK()`, suma acumulada `SUM() OVER()`, agregación condicional).
* **Visualización de Datos:** Power BI Desktop (Navegadores interactivos de marcadores, tarjetas personalizadas, gráficos comparativos de tendencias).

---

<details>
<summary> <b>Ver desglose visual por pregunta de negocio (Marcadores, Tooltips y Drill-Down)</b></summary>
<br>

### 1. Comparativa Interanual (2025 vs. 2026) — Marcadores Interactivos
Alternancia mediante botones entre el volumen total anual y la variación mensual neta (`€`) y porcentual (`%`), destacando el repunte positivo de **agosto**.

| 1a. Suma de Ventas por Año | 1b. Diferencia YoY y Crecimiento (%) |
| :---: | :---: |
| ![1a](powerbi/1a.png) | ![1b](powerbi/1b.png) |

---

### 2. Patrones Semanales: Volumen vs. Ticket Promedio
Identificación de los días de mayor actividad (**jueves** y **domingos**) frente al ticket medio por transacción, con resaltado interactivo.

![2](powerbi/2.png)

---

### 3. Días Récord y Tooltip Personalizado por Ciudad
Al posicionar el cursor sobre los picos diarios de facturación, se despliega una vista emergente con el desglose exacto por plaza (**Madrid: 359,99 €**, **Cádiz: 129,99 €**, **Getafe: 89,99 €**).

![3a](powerbi/3a.png)

---

### 4. Concentración de Proveedores (Curva de Pareto)
Relación entre el recuento de operaciones y el porcentaje acumulado de ingresos para evaluar la dependencia del catálogo.

![4](powerbi/4.png)

---

### 6. Jerarquía Temporal de Ventas Máximas (Drill-Down)
Exploración granular desde la vista anual (`6c`) pasando por trimestre (`6`), mes (`6a`) y día (`6b`).

| 6c. Vista por Año | 6. Vista por Trimestre |
| :---: | :---: |
| ![6c](powerbi/6c.png) | ![6](powerbi/6.png) |

| 6a. Vista por Mes | 6b. Vista por Día |
| :---: | :---: |
| ![6a](powerbi/6a.png) | ![6b](powerbi/6b.png) |

---

### 7. Top 10 Ciudades por Volumen de Ventas
Ranking de las plazas comerciales con mayor número de operaciones registradas a nivel nacional (**Madrid**, **Las Palmas de Gran Canaria**, **Málaga**).

![7](powerbi/7.png)

</details>
