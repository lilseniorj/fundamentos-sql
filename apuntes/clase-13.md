# Clase 13 — UPDATE: cómo actualizar datos en SQL

SQL de la clase: [`sql/clase-13.sql`](../sql/clase-13.sql).

## Resumen (lo que entendí)

```sql
UPDATE tabla
SET columna = valor, otra_columna = otro_valor   -- varias columnas separadas por coma
WHERE condición                                   -- QUÉ filas se tocan
RETURNING columnas;                               -- opcional: muestra cómo quedaron
```

- `SET` dice **qué** cambia y `WHERE` dice **dónde**.
- `SET precio = precio * 1.10` usa el valor actual para calcular el nuevo (+10 %).
- `RETURNING` devuelve las filas ya modificadas, así no hace falta un `SELECT` después.
- **Regla de oro:** después de `UPDATE` siempre va `WHERE`. Sin `WHERE` se modifican **todas** las filas,
  y una vez confirmado no hay forma de deshacerlo.

## Explicación y correcciones

1. **`UPDATE` cambia valores, no estructura.** El resumen dice que modifica "cualquier elemento dentro
   de un campo, una fila o cualquier lugar dentro de una tabla". Es más preciso decir que `UPDATE` cambia
   **valores de columnas en filas que ya existen**. No agrega filas (eso es `INSERT`, clase 11) ni
   columnas (eso es `ALTER TABLE`, clase 10).
2. **El `WHERE` puede estar y aun así ser peligroso.** La regla de oro no es solo *poner* `WHERE`, sino
   que apunte a lo que crees:
   - `WHERE cliente_id = 1` toca como máximo 1 fila, porque es la **llave primaria**.
   - `WHERE nombre = 'María'` puede tocar a todas las Marías. Para cambiar *un* registro, filtra por la PK.
   - `WHERE telefono = NULL` **no toca ninguna fila**: nada es "igual" a `NULL` (clase 8). Se escribe
     `WHERE telefono IS NULL`.
3. **¿Cómo comprobar que solo cambió 1 fila?** El desafío lo pide y la clase no lo explica. Hay dos señales:
   el mensaje `UPDATE 1` (la cantidad de filas afectadas) y la cantidad de filas que devuelve `RETURNING`.
   Si ves `UPDATE 40`, algo salió mal. Con `BEGIN` todavía puedes hacer `ROLLBACK` (clase 10).
4. **"Sin Control Z"**: esta vez el resumen lo dice bien: *"una vez confirmada la operación"*. Igual que con
   `ALTER`, dentro de `BEGIN ... ROLLBACK` el `UPDATE` sí se deshace.
5. **`precio * 1.10` no es idempotente.** Si lo ejecutas **dos veces**, el precio sube un 21 %, no un 10 %.
   `899.99 → 989.99 → 1088.99`. Al repetir una celda en OneCompiler o en un editor, el aumento se aplica otra vez.
6. **El redondeo lo hace la columna.** `899.99 × 1.10 = 989.989`, y se guarda `989.99` porque `precio` es
   `NUMERIC(10,2)` y PostgreSQL redondea a 2 decimales al guardar (clase 8).
7. **`RETURNING` es de PostgreSQL**, no del estándar SQL. SQL Server tiene algo parecido (`OUTPUT`) y
   MySQL no lo tiene en `UPDATE`. También funciona con `INSERT` y `DELETE` en PostgreSQL.
8. **Meter el segundo apellido en `nombre` va contra la normalización.** El ejemplo hace
   `SET nombre = 'María González Reyes'`. Funciona, pero mezcla nombre y apellidos en una sola columna,
   y eso rompe la **atomicidad** (1FN, clase 6). Así no puedes ordenar ni buscar por apellido. El CSV de
   TiendaLatam sí los separa (`Nombre`, `Apellido`). Es consecuencia de la tabla simplificada de la clase 8.
9. **Los datos de la clase no son los del CSV:**
   - En `06_Clientes.csv`, el cliente 1 es **Martín García**, no María González.
   - En `07_Productos.csv` no hay ninguna laptop de `899.99`. La de la categoría 1 cuesta `2299.99`.

   La categoría 1 sí es Electrónica en los dos. Parece que el profe usa su propia carga de datos de prueba.
10. **Esto arregla el problema de la clase 10.** Allá, `ADD COLUMN fecha_ingreso ... DEFAULT CURRENT_DATE`
    dejó a todos con la fecha de hoy. Con `UPDATE` se pone la real:
    `UPDATE empleados SET fecha_ingreso = '2020-04-01' WHERE empleado_id = 1;`

## Ejemplo con TiendaLatam

El negocio sube un 10 % la Electrónica (`categoria_id = 1`). Con los precios del CSV:

| producto_id | nombre | antes | después |
|---|---|---|---|
| 1 | Laptop HP ProBook 450 | 2299.99 | 2529.99 |
| 2 | Monitor Dell 24 FHD | 389.99 | 428.99 |
| 3 | Smartphone Samsung A55 | 599.99 | 659.99 |

Si este `UPDATE` olvidara el `WHERE`, también subirían el café, los libros y los juguetes: los 39 productos.

Lo que **no** cambia: lo que ya se vendió. `DetallePedidos.PrecioUnitario` conserva el precio del momento
de la venta (clase 2). El pedido 31 sigue diciendo `596.33` por el smartphone, aunque el catálogo ahora diga `659.99`.

## Preguntas para comprobar que entendí
1. ¿Por qué `WHERE cliente_id = 1` es más seguro que `WHERE nombre = 'María'`?
2. ¿Qué filas modifica `UPDATE clientes SET activo = false WHERE telefono = NULL;`?
3. Si ejecutas dos veces `SET precio = precio * 1.10`, ¿cuánto sube el precio en total?
4. ¿Qué dos señales te dicen cuántas filas cambió un `UPDATE`?
5. Después del aumento, ¿cambia el `PrecioUnitario` de los pedidos viejos? ¿Por qué?
