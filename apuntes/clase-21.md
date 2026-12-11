# Clase 21 — GROUP BY y funciones de agregación

SQL de la clase: [`sql/clase-21.sql`](../sql/clase-21.sql). Todos los resultados de estos apuntes
salieron de **mi base `tiendalatam`** (PostgreSQL local), no del video.

## Resumen (lo que entendí)

- Las **funciones de agregación** resumen muchas filas en un solo valor: `COUNT`, `SUM`, `AVG`, `MAX`, `MIN`.
- `GROUP BY` arma **grupos** y la agregación se calcula una vez por grupo.
- **Regla de oro:** toda columna del `SELECT` que **no** sea una agregación tiene que estar en el `GROUP BY`.
  Si no, la consulta falla.
- `EXTRACT(YEAR FROM fecha)` y `EXTRACT(MONTH FROM fecha)` no son agregaciones: si van en el `SELECT`,
  también van en el `GROUP BY`.
- Se pueden poner varias agregaciones en la misma consulta (`COUNT(*)`, `SUM(total)`…) sin agregarlas al `GROUP BY`.

Orden en que se escriben: `SELECT … FROM … WHERE … GROUP BY … ORDER BY … LIMIT …`

## Explicación y correcciones

1. **En mi base las columnas no se llaman `cliente_id`.** El resumen usa `cliente_id`, pero el script de
   la clase 20 creó `ClienteID` sin comillas, y PostgreSQL lo guardó como **`clienteid`**. Lo probé y falla:
   `ERROR: column "cliente_id" does not exist — HINT: Perhaps you meant "pedidos.clienteid"`.
   En cambio, `fechaPedido` sí funciona, porque sin comillas PostgreSQL lo pasa a `fechapedido`, que es como se llama.
2. **Un número del resumen está mal.** Enero de 2023 suma **8,387.80**, no 8,377.80. Lo demás coincide
   con mi base: 8 pedidos en enero, y 5 pedidos por 5,496.69 en febrero.
3. **Empates en el top 10.** El resumen dice "el cliente 81 tiene seis pedidos". En mi base, el cliente
   **100 también tiene 6**. Con `ORDER BY cantidad_pedidos DESC` solamente, el orden entre empatados no
   está garantizado, y con `LIMIT` un empate puede quedar afuera sin aviso. Se arregla con un segundo
   criterio: `ORDER BY cantidad_pedidos DESC, clienteid`.
4. **`COUNT(*)` no es igual a `COUNT(columna)`.** `COUNT(*)` cuenta filas. `COUNT(telefono)` cuenta solo
   las filas donde `telefono` **no es `NULL`**. Por eso la clase cuenta "clientes y teléfonos" en la misma
   consulta. En mi base dan igual (100 y 100) porque todos tienen teléfono, pero con un solo `NULL` dejarían
   de coincidir.
5. **`SUM(total)` incluye los pedidos cancelados.** Hay **25 pedidos `Cancelado` por 27,797.70**. Un reporte
   de "cuánto vendimos" debería filtrarlos con `WHERE estado <> 'Cancelado'`, que va **antes** del `GROUP BY`.
   En enero y febrero de 2023 no hay cancelados, por eso los números de la clase no cambian, pero en otros meses sí.
6. **Desafío 3: agrupar solo por mes mezcla años.** Los pedidos van de 2023-01 a 2024-12. Con solo
   `EXTRACT(MONTH ...)`, "enero" da **19**, que son los 8 de 2023 más los 11 de 2024 juntos. Para un reporte
   mes a mes hay que agrupar por **año y mes**, como en el ejemplo de la clase.
7. **La regla de oro tiene una excepción en PostgreSQL.** Si agrupas por la **llave primaria** de una tabla,
   puedes poner en el `SELECT` las otras columnas de esa tabla sin repetirlas en el `GROUP BY`. Por ejemplo,
   `GROUP BY c.clienteid` permite mostrar `c.nombre`, porque la PK ya identifica una sola fila. Se usa con JOIN (clase 23).
8. **Atajos de PostgreSQL:** `GROUP BY 1, 2` agrupa por la 1.ª y la 2.ª columna del `SELECT`, y en
   PostgreSQL también se puede agrupar por el alias (`GROUP BY año, mes`). Es más corto que repetir el
   `EXTRACT(...)`, pero no todos los motores lo aceptan.
9. **`AVG` devuelve muchos decimales.** En Belleza (categoría 7), el promedio sale `86.6566666666666667`.
   Para un reporte se usa `ROUND(AVG(precio), 2)`, que da `86.66`.
10. **`WHERE` filtra filas antes de agrupar.** Por eso el desafío 1 usa `WHERE activo = true`. Para filtrar
    **grupos** después de agrupar (por ejemplo, "países con más de 10 clientes") se usa `HAVING` (clase 22).
    Ese `WHERE activo = true` funciona gracias a la corrección de la clase 20: antes, `activo` era `INT` en `clientes`.

## Ejemplo con TiendaLatam — los 3 desafíos, con mis resultados

**1. Clientes activos por país.** Los 100 clientes están activos. Los que más tienen son Paraguay (8) y Argentina (1), con 11 cada uno.

| paisid | activos |
|---|---|
| 1 (Argentina) / 8 (Paraguay) | 11 |
| 2 (Chile) / 7 (Uruguay) | 10 |
| 4 (Colombia) | 9 |
| … | … |
| 10 (Ecuador) | 5 |

Verificación del profe: la suma de todos los grupos da **100** = `SELECT COUNT(*) FROM clientes WHERE activo = true`. ✔
(Los nombres de país los puse a mano. Para que salgan solos hace falta JOIN con `paises`, clase 23.)

**2. Precio promedio y máximo por categoría.**

| categoriaid | promedio | máximo |
|---|---|---|
| 1 Electrónica | 611.24 | 2299.99 |
| 2 Ropa y Calzado | 134.99 | 249.99 |
| 3 Hogar y Decoración | 307.99 | 599.99 |
| 4 Alimentación | 20.49 | 24.99 |
| 5 Deportes y Outdoors | 259.99 | 899.99 |
| 6 Libros y Educación | 35.24 | 59.99 |
| 7 Belleza y Cuidado Personal | 86.66 | 139.99 |
| 8 Juguetes y Entretenimiento | 51.24 | 89.99 |

**3. Pedidos por mes:** van agrupados por **año y mes** (ver el punto 6). Primeros meses: 2023-01 → 8, 2023-02 → 5, 2023-03 → 11.

## Preguntas para comprobar que entendí
1. ¿Por qué falla `SELECT clienteid, estado, COUNT(*) FROM pedidos GROUP BY clienteid;`?
2. ¿En qué caso `COUNT(*)` y `COUNT(telefono)` dan números distintos?
3. ¿Por qué "enero" da 19 pedidos si en enero de 2023 hubo 8?
4. ¿Dónde va el filtro para excluir los pedidos cancelados: antes o después del `GROUP BY`?
5. Si dos clientes empatan en el puesto 10, ¿cuál aparece con `LIMIT 10`? ¿Cómo lo vuelves predecible?
