# Clase 02 — Conoce TiendaLatam

Material: `material-profe/playbook-conoce-tiendalatam_*.pdf` y `material-profe/tiendalatam_csv_*.zip`
(descomprimido en `material-profe/tiendalatam_csv/TiendaLatam_CSV/`).

## Resumen (lo que entendí)

Una sola compra (María en Bogotá: un smartphone y tres paquetes de café) genera muchas piezas de
información: quién compró, dónde, cuándo, quién atendió, qué productos, a qué precio, de qué
categoría, qué tipo de cliente es y en qué país. Toda esa información de TiendaLatam vive en
**9 tablas** conectadas por identificadores, en lugar de una sola tabla gigante donde todo se repite.

### ¿Por qué 9 tablas y no 1?
Si cada fila fuera una venta con todo adentro (cliente, correo, país, sucursal, empleado, producto,
categoría, precio…), una compra de 3 productos repetiría 3 veces los datos del cliente y de la
sucursal. Repetir datos → inconsistencias, errores y desperdicio. Solución: cada tipo de información
en su tabla, y las tablas se conectan con **claves foráneas** (un número que apunta al ID de otra tabla).

### Los 3 grupos de tablas

| Grupo | Tabla (CSV) | ¿Qué representa 1 fila? | Claves foráneas (apunta a…) |
|---|---|---|---|
| Catálogos | `01_Paises` | Un país (12) | — |
| Catálogos | `02_Categorias` | Una categoría de producto (8) | — |
| Catálogos | `03_TiposCliente` | Un nivel de cliente: Regular, Premium, Corporativo, VIP | — |
| Operación | `04_Sucursales` | Una tienda física | `PaisID` → Paises |
| Operación | `05_Empleados` | Una persona que trabaja en una tienda | `SucursalID` → Sucursales |
| Operación | `06_Clientes` | Un comprador | `PaisID` → Paises, `TipoClienteID` → TiposCliente |
| Operación | `07_Productos` | Un artículo del catálogo | `CategoriaID` → Categorias |
| Ventas | `08_Pedidos` | Una venta completa (cabecera) | `ClienteID`, `SucursalID`, `EmpleadoID` |
| Ventas | `09_DetallePedidos` | Un producto dentro de una venta | `PedidoID` → Pedidos, `ProductoID` → Productos |

- **Catálogos**: los "diccionarios" del negocio. Se crean primero porque los demás dependen de ellos.
- **Operación**: las entidades del día a día.
- **Ventas**: `Pedidos` dice *quién, dónde, cuándo, quién atendió y cuánto se cobró en total*;
  **no** guarda los productos. Eso va en `DetallePedidos`, una fila por producto.

### Formato CSV (del video)
CSV = *Comma Separated Values*: valores separados por comas. La **primera fila** tiene los
nombres de las columnas y **cada fila siguiente es un registro**. Se abre con Excel, Google Sheets
o cualquier editor de texto (en VS Code se ve directo).

### ¿Por qué Pedidos y DetallePedidos están separados? (del video)
Si los productos fueran dentro de `Pedidos`, solo habría dos opciones y las dos son malas:
- **Columnas `producto1`, `producto2`, `producto3`…**: si alguien compra 15 artículos, te quedas
  sin columnas; si compra 1, las demás quedan vacías.
- **Repetir el pedido en cada fila**: corregir un dato (por ejemplo el empleado) obliga a cambiarlo
  en varias filas, y basta un error para que los datos se contradigan.

Solución: `Pedidos` guarda la información general **una sola vez** y `DetallePedidos` crea
**una fila por cada producto distinto** (con su `Cantidad`).

### Precio histórico
`DetallePedidos.PrecioUnitario` guarda el precio **al momento de la venta**, no el precio actual
de `Productos.Precio`. Si el producto sube o baja después, el recibo viejo no cambia.

## Explicación y correcciones

Cosas en las que el PDF y los CSV **no coinciden**. No son errores tuyos, pero conviene saberlas para no confundirse:

1. **Colombia no es el ID 2.** El PDF dice que en Sucursales "la columna país dice 2, que es Colombia".
   En `01_Paises.csv` el 2 es **Chile** y Colombia es el **4** (`4,CO,Colombia`). La idea es la
   misma: la sucursal guarda un número, no el nombre. Pero en los datos reales el número es otro.
2. **Volumen.** El PDF habla de 850 sucursales y 2,4 millones de clientes. Los CSV son una
   **muestra**: 12 países, 8 categorías, 4 tipos de cliente, 20 sucursales, 40 empleados,
   100 clientes, 39 productos, 200 pedidos y 597 filas de detalle.
3. **Nombres de columnas.** El PDF dice que busques columnas que terminen en `_id`. En los CSV
   terminan en `ID` sin guion bajo (`PaisID`, `ClienteID`…). Seguramente en PostgreSQL se
   usará `pais_id`, porque es la convención. Lo confirmamos en la clase 20, cuando se crea la base.
4. **Columnas que el PDF no menciona:**
   - `Paises.Continente`
   - `Productos.CodigoProducto` (ej. `ELEC-003`) y `Productos.Activo`
   - `Clientes.Ciudad` (es texto, no clave foránea), `Clientes.FechaRegistro` y `Clientes.Activo`
   - `Pedidos.Estado` (Completado, Enviado, En proceso, Cancelado) y `Pedidos.Notas`
5. **Teléfono vacío.** El PDF dice que el teléfono del cliente puede quedar vacío. En la muestra,
   los 100 clientes tienen teléfono. La regla sigue valiendo (es opcional), solo que aquí no hay
   ningún caso.
6. **Video vs. CSV: número de columnas.**
   - El video dice que *Países* tiene 3 columnas. El CSV tiene 4: `PaisID, CodigoPais, NombrePais, Continente`.
   - El video dice que *Categorías* tiene "solo dos columnas". El CSV tiene 3: `CategoriaID, NombreCategoria, Descripcion`.
   - Los nombres de las categorías también cambian. No hay "ropa" ni "alimentos y bebidas": son
     *Ropa y Calzado*, *Alimentación*, etc. En total son 8 categorías, no 4.
7. **¿4 filas o 2 filas para María?** El PDF dice 4 filas en `DetallePedidos` (1 smartphone + 3
   paquetes de café). El **video corrige esto**: son **2 filas**, una por el smartphone y otra por
   el café, porque la tabla tiene la columna `Cantidad` (café → `Cantidad = 3`). El video también
   dice "si alguien compró tres artículos, habrá tres filas". Es más preciso decir **tres productos
   distintos**: 3 unidades del mismo producto son una sola fila.
8. El PDF menciona clases que todavía no viste ("ya lo viste en la clase de normalización", "de
   llaves foráneas", "de borrado lógico"). Está escrito como repaso. Es normal que todavía no te
   suenen: son las clases 6, 9 y 14.

## Ejemplo con TiendaLatam

En los datos no hay una "María", así que sigamos un pedido real de **Bogotá**: el **pedido 31**.

`08_Pedidos.csv`
```
PedidoID,ClienteID,SucursalID,EmpleadoID,FechaPedido,Estado,Total
31,77,8,21,2023-03-08 16:09:00,Completado,1395.19
```
- `SucursalID = 8` → `04_Sucursales`: *Sucursal Bogotá Chapinero*, `PaisID = 4` → `01_Paises`: **Colombia**.
- `ClienteID = 77` → `06_Clientes`: Ignacio Díaz, `TipoClienteID = 1` → **Regular**.
- `EmpleadoID = 21` → `05_Empleados`: Carlos García, Vendedor Senior.

`09_DetallePedidos.csv` (2 filas que apuntan al mismo pedido 31)
```
DetalleID,PedidoID,ProductoID,Cantidad,PrecioUnitario
89,31,3,2,596.33     → Smartphone Samsung A55 (hoy en catálogo: 599.99)
90,31,17,1,202.53    → Cafetera Nespresso Vertuo (hoy en catálogo: 199.99)
```
Comprobación: `2 × 596.33 + 1 × 202.53 = 1395.19` = `Pedidos.Total`. ✔
También se ve el **precio histórico**: se cobró 596.33 por el smartphone, pero hoy el catálogo dice 599.99.

> Curiosidad: Ignacio (cliente 77) es de Paraguay (`PaisID = 8`) y el empleado 21 trabaja en la
> sucursal 1 (Buenos Aires), pero el pedido es en Bogotá. Son datos de práctica generados al azar.
> Una clave foránea solo garantiza que el número **exista** en la otra tabla. No revisa que la
> combinación tenga sentido para el negocio.

En esta clase no se escribe SQL, así que todavía no hay `sql/clase-02.sql`. Las consultas para
cruzar estas tablas llegan con la base creada (clase 20) y los JOIN (clase 23).

## Preguntas para comprobar que entendí
1. ¿Por qué `Pedidos` no tiene una columna `ProductoID`?
2. Si María compra 1 smartphone y 3 paquetes de café, ¿cuántas filas hay en `Pedidos` y cuántas en
   `DetallePedidos`? ¿Qué valor tiene `Cantidad` en cada fila? (Ver el punto 7 de correcciones.)
3. ¿Cuáles son las 3 tablas que se crean primero y por qué?
4. Si el precio del Smartphone Samsung A55 cambia mañana, ¿qué columna cambia y cuál no?
5. ¿A qué tabla apunta `Clientes.TipoClienteID`? ¿Y `Sucursales.PaisID`?
6. ¿Qué dos problemas tendría poner columnas `producto1`, `producto2`, `producto3` dentro de `Pedidos`?
