# Clase 10 — ALTER TABLE: cómo modificar tablas sin perder datos

SQL de la clase: [`sql/clase-10.sql`](../sql/clase-10.sql).

## Resumen (lo que entendí)

`ALTER TABLE tabla <acción>;` cambia una tabla que ya existe sin borrarla ni recrearla.

| Acción | Ejemplo de la clase |
|---|---|
| Agregar columna | `ADD COLUMN email TEXT` |
| Cambiar tipo | `ALTER COLUMN email TYPE VARCHAR(100)` |
| Poner o quitar obligatoriedad | `ALTER COLUMN email SET NOT NULL` / `DROP NOT NULL` |
| Renombrar columna | `RENAME COLUMN cargo TO puesto` |
| Agregar restricción con nombre | `ADD CONSTRAINT email_unico UNIQUE (email)` |
| Quitar restricción | `DROP CONSTRAINT email_unico` |
| Borrar columna | `DROP COLUMN activo` |
| Renombrar tabla | `RENAME TO empleados_v2` |

- `ADD` sirve para cosas **nuevas** y `ALTER COLUMN` para cambiar una columna que **ya existe**.
- `DROP` borra para siempre, así que hay que usarlo con cuidado en producción.
- Ponerle nombre propio a las restricciones facilita administrarlas después.

## Explicación y correcciones

La clase muestra cada comando sobre una tabla **vacía**. El matiz que falta es que casi todos los
`ALTER` se comportan distinto cuando la tabla **ya tiene filas**, y en producción siempre las tiene:

1. **`ADD COLUMN ... NOT NULL` necesita un `DEFAULT` si hay filas.** Si `empleados_demo` tiene 40
   empleados y haces `ADD COLUMN fecha_ingreso DATE NOT NULL` sin `DEFAULT`, **falla**, porque las
   40 filas quedarían en `NULL`. Con `DEFAULT CURRENT_DATE` funciona, pero ojo con lo que guarda.
2. **El `DEFAULT` rellena las filas viejas con un dato que puede ser falso.** Con
   `ADD COLUMN fecha_ingreso DATE NOT NULL DEFAULT CURRENT_DATE`, **todos** los empleados que ya
   existían quedan con la fecha de **hoy**. En el CSV, Carlos García (empleado 1) ingresó el
   `2020-04-01`, y quedaría registrado como si hubiera entrado hoy. El `DEFAULT` sirve para las
   filas **nuevas**. Para las viejas hay que cargar el dato real con `UPDATE` (clase 13).
3. **`SET NOT NULL` falla si ya hay algún `NULL`.** La clase menciona que se puede agregar
   `NOT NULL` pero no muestra el código: `ALTER TABLE empleados_demo ALTER COLUMN email SET NOT NULL;`.
   Si algún empleado tiene el email vacío, PostgreSQL lo rechaza. Primero hay que llenar los vacíos.
4. **`ADD CONSTRAINT ... UNIQUE` falla si ya hay repetidos.** PostgreSQL revisa los datos que ya
   están. Si dos empleados comparten email, no te deja crear `email_unico` hasta que lo arregles.
   (Varios `NULL` sí se permiten, como vimos en la clase 8.)
5. **`ALTER COLUMN ... TYPE` puede fallar o necesitar `USING`.**
   - `TEXT → VARCHAR(100)` funciona solo si ningún valor pasa de 100 caracteres.
   - Si la conversión no es automática, por ejemplo un `TEXT` que guarda `'2299.99'` y quieres
     pasarlo a `NUMERIC`, hay que decir cómo convertirlo:
     `ALTER COLUMN precio TYPE NUMERIC(10,2) USING precio::NUMERIC;`
   - Dato extra: en PostgreSQL, `TEXT` y `VARCHAR(n)` rinden igual. `VARCHAR(n)` solo agrega el
     control de largo máximo.
6. **"No existe Control Z": cierto a medias.** En PostgreSQL los `ALTER TABLE` se pueden deshacer
   **si van dentro de una transacción** que todavía no confirmaste:
   ```sql
   BEGIN;
   ALTER TABLE empleados_demo DROP COLUMN activo;
   ROLLBACK;   -- la columna y sus datos vuelven
   ```
   Lo que es irreversible es el `DROP` **ya confirmado** (`COMMIT`). Por defecto cada sentencia se
   confirma sola (autocommit), y por eso la clase dice que no hay vuelta atrás. En MySQL esto **no**
   funciona, porque allá un `ALTER` confirma solo.
7. **`DROP COLUMN` / `DROP CONSTRAINT` pueden fallar por dependencias (enlace con la clase 9).**
   Si `pedidos.empleado_id` es clave foránea hacia `empleados`, PostgreSQL **no** te deja borrar la
   llave primaria de `empleados` porque otra tabla depende de ella. Para forzarlo existe `CASCADE`,
   que también borra lo que depende. Es peligroso y hay que usarlo sabiendo qué arrastra.
8. **`RENAME TO` no rompe las claves foráneas, pero sí tus consultas.** Las FK apuntan a la tabla
   internamente, no por su nombre, así que siguen funcionando. Lo que se rompe es cualquier
   consulta o código de la aplicación que diga `empleados_demo`.
9. **Nombres automáticos de restricciones.** En la clase 8, el `UNIQUE` del correo no tenía nombre y
   PostgreSQL le puso uno solo: `clientes_correo_electronico_key`. Por eso conviene `ADD CONSTRAINT`
   con nombre: `DROP CONSTRAINT email_unico` es más fácil de escribir que adivinar el nombre automático.
10. **Acciones que la clase no muestra pero existen:** `ALTER COLUMN ... SET DEFAULT valor` /
    `DROP DEFAULT` (cambiar o quitar el valor por defecto) y `ADD CONSTRAINT nombre CHECK (...)`
    (la que habría frenado el año 2323 de la clase 8).
11. **No sabemos cómo se creó `empleados_demo`.** El resumen no trae su `CREATE TABLE`. Solo se
    sabe que tenía una columna `cargo`. En el `.sql` armé una versión mínima para poder correr todo
    en OneCompiler, marcada como mía.

## Ejemplo con TiendaLatam

Supongamos que ya cargaste los empleados de `05_Empleados.csv` y el negocio pide **guardar el
celular corporativo** de cada uno, obligatorio de aquí en adelante:

```sql
-- 1. Se agrega opcional; si fuera NOT NULL fallaría porque los 40 empleados no tienen el dato
ALTER TABLE empleados ADD COLUMN celular VARCHAR(20);

-- 2. Se llena para los que ya existen (UPDATE, clase 13)
-- UPDATE empleados SET celular = '...' WHERE empleado_id = ...;

-- 3. Cuando ya no queda ninguno vacío, se vuelve obligatorio
ALTER TABLE empleados ALTER COLUMN celular SET NOT NULL;

-- 4. Y se impide que dos empleados compartan número
ALTER TABLE empleados ADD CONSTRAINT celular_unico UNIQUE (celular);
```

Es el patrón de siempre en producción: **agregar opcional → llenar → endurecer**.

## Preguntas para comprobar que entendí
1. ¿Por qué falla `ADD COLUMN x DATE NOT NULL` en una tabla con filas, y por qué con `DEFAULT` sí funciona?
2. Si agregas `fecha_ingreso ... DEFAULT CURRENT_DATE` a una tabla con 40 empleados, ¿qué fecha queda en esos 40? ¿Está bien?
3. ¿Qué diferencia hay entre `ADD COLUMN` y `ALTER COLUMN`?
4. ¿Cómo deshaces un `DROP COLUMN` en PostgreSQL? ¿En qué caso ya no se puede?
5. ¿Qué pasa con una clave foránea que apunta a `empleados_demo` si renombras la tabla a `empleados_v2`?
