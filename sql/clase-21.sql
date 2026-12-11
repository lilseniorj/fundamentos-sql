-- =====================================================================
-- Clase 21 — GROUP BY y funciones de agregación
-- Base: tiendalatam (PostgreSQL local + pgAdmin)
-- Ojo: las columnas se llaman clienteid, fechapedido… (sin guion bajo; ver clase 20)
-- Resultados verificados en mi base el 2026-12-10.
-- =====================================================================

-- 1. COUNT (profe) -------------------------------------------------------
SELECT COUNT(*) AS total_clientes FROM clientes;                     -- 100

SELECT COUNT(*)        AS total_clientes,
       COUNT(telefono) AS con_telefono                               -- no cuenta los NULL
FROM clientes;                                                       -- 100 | 100


-- 2. Top 10 de clientes por cantidad de pedidos (profe) ------------------
--    La clase escribe "cliente_id"; en mi base es "clienteid".
--    Agregué un desempate (clienteid) para que el orden sea siempre el mismo.
SELECT clienteid, COUNT(*) AS cantidad_pedidos
FROM pedidos
GROUP BY clienteid
ORDER BY cantidad_pedidos DESC, clienteid
LIMIT 10;                                -- 81 → 6, 100 → 6, 24 → 5, 33 → 5, 61 → 5 …


-- 3. Pedidos y monto por año y mes (profe) -------------------------------
SELECT EXTRACT(YEAR  FROM fechapedido) AS año,
       EXTRACT(MONTH FROM fechapedido) AS mes,
       COUNT(*)   AS pedidos_en_mes,
       SUM(total) AS total_pedidos
FROM pedidos
GROUP BY EXTRACT(YEAR FROM fechapedido), EXTRACT(MONTH FROM fechapedido)
ORDER BY año, mes;                       -- 2023-1 → 8 | 8387.80 ; 2023-2 → 5 | 5496.69

-- Error a propósito: falta una columna no agregada en el GROUP BY
--   ERROR: column "pedidos.fechapedido" must appear in the GROUP BY clause
--          or be used in an aggregate function
-- SELECT EXTRACT(YEAR FROM fechapedido) AS año, EXTRACT(MONTH FROM fechapedido) AS mes, COUNT(*)
-- FROM pedidos
-- GROUP BY EXTRACT(YEAR FROM fechapedido);


-- =====================================================================
-- Desafíos del profe
-- =====================================================================

-- D1. Clientes activos por país
SELECT paisid, COUNT(*) AS clientes_activos
FROM clientes
WHERE activo = true
GROUP BY paisid
ORDER BY clientes_activos DESC, paisid;  -- 1 → 11, 8 → 11, 2 → 10, 7 → 10, …

-- Verificación: la suma de los grupos tiene que dar lo mismo
SELECT COUNT(*) FROM clientes WHERE activo = true;   -- 100

-- D2. Precio promedio y máximo por categoría
SELECT categoriaid,
       ROUND(AVG(precio), 2) AS precio_promedio,
       MAX(precio)           AS precio_maximo
FROM productos
GROUP BY categoriaid
ORDER BY categoriaid;

-- D3. Pedidos por mes. Hay que agrupar por AÑO y mes: los datos van de 2023-01 a 2024-12.
SELECT EXTRACT(YEAR  FROM fechapedido) AS año,
       EXTRACT(MONTH FROM fechapedido) AS mes,
       COUNT(*) AS pedidos
FROM pedidos
GROUP BY 1, 2               -- atajo de PostgreSQL: 1.ª y 2.ª columna del SELECT
ORDER BY 1, 2;

-- Lo que pasa si agrupas SOLO por mes: se mezclan los dos años
SELECT EXTRACT(MONTH FROM fechapedido) AS mes, COUNT(*) AS pedidos
FROM pedidos
GROUP BY 1
ORDER BY 1;                 -- enero = 19 (8 de 2023 + 11 de 2024)


-- =====================================================================
-- Mis pruebas (no son del profe)
-- =====================================================================

-- Pedidos por estado: hay 25 cancelados por 27,797.70
SELECT estado, COUNT(*) AS pedidos, SUM(total) AS monto
FROM pedidos
GROUP BY estado
ORDER BY pedidos DESC;

-- Ventas reales por mes: sin los cancelados (el WHERE va ANTES del GROUP BY)
SELECT EXTRACT(YEAR  FROM fechapedido) AS año,
       EXTRACT(MONTH FROM fechapedido) AS mes,
       COUNT(*)   AS pedidos,
       SUM(total) AS ventas
FROM pedidos
WHERE estado <> 'Cancelado'
GROUP BY 1, 2
ORDER BY 1, 2;
