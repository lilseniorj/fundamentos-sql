# Dudas y errores

| Fecha | Clase | Duda o error | Explicación / solución |
|---|---|---|---|
| 2026-12-05 | 02 | El PDF dice que Colombia es el ID 2 en Países | En `01_Paises.csv` el 2 es Chile y Colombia es el 4. El concepto (guardar el ID, no el nombre) es el mismo. |
| 2026-12-05 | 02 | El PDF dice que las claves foráneas terminan en `_id` | En los CSV terminan en `ID` (`PaisID`, `ClienteID`). Hay que ver cómo quedan en PostgreSQL (clase 20). |
| 2026-12-05 | 02 | 850 sucursales y 2,4 M de clientes vs. los CSV | Los CSV son una muestra: 20 sucursales, 100 clientes, 200 pedidos, 597 filas de detalle. |
| 2026-12-05 | 02 | ¿3 paquetes de café son 3 filas en Detalle o 1? | El PDF habla de 4 filas en total, pero `DetallePedidos` tiene `Cantidad`. Lo normal es 1 fila por producto distinto, con su cantidad. **Resuelto con el video:** son 2 filas (smartphone y café con `Cantidad = 3`). |
| 2026-12-05 | 02 | El video dice que Países tiene 3 columnas y Categorías 2 | En los CSV, Países tiene 4 (falta `Continente`) y Categorías tiene 3 (falta `Descripcion`). Las categorías son 8, con otros nombres (*Ropa y Calzado*, *Alimentación*…). |
| 2026-12-05 | 02 | El pedido 31 (Bogotá) tiene un cliente de Paraguay y un empleado de la sucursal de Buenos Aires | Son datos de práctica. Una FK solo garantiza que el ID exista, no que la combinación tenga sentido para el negocio. |
