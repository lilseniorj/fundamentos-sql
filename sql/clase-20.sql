-- =====================================================================
-- Clase 20 — Crea la base de datos TiendaLatam
-- Motor: PostgreSQL (Postgres.app) + pgAdmin. Base: tiendalatam
-- =====================================================================

-- ---------------------------------------------------------------------
-- PARTE 1. Script con el que se crearon las tablas.
-- Fuente: copiado de los COMENTARIOS de la clase (no es del profe).
-- Recuperado del historial de pgAdmin el 2026-12-10.
-- Problema: la segunda mitad (Clientes → DetallePedidos) no tiene NOT NULL,
-- usa INT en "Activo" y le faltan 5 claves foráneas. Se corrige en la PARTE 3.
-- ---------------------------------------------------------------------

CREATE TABLE Paises (
    PaisID INT PRIMARY KEY,
    CodigoPais VARCHAR(5) NOT NULL,
    NombrePais VARCHAR(100) NOT NULL,
    Continente VARCHAR(100) NOT NULL
);

CREATE TABLE Categorias (
    CategoriaID INT PRIMARY KEY,
    NombreCategoria VARCHAR(150) NOT NULL,
    Descripcion TEXT
);

CREATE TABLE TiposCliente (
    TipoClienteID INT PRIMARY KEY,
    NombreTipo VARCHAR(50) NOT NULL,
    Descripcion TEXT
);

CREATE TABLE Sucursales (
    SucursalID INT PRIMARY KEY,
    NombreSucursal VARCHAR(150) NOT NULL,
    Ciudad VARCHAR(100) NOT NULL,
    PaisID INT NOT NULL,
    DireccionCompleta TEXT,
    Activo BOOLEAN NOT NULL,
    CONSTRAINT fk_sucursal_pais FOREIGN KEY (PaisID) REFERENCES Paises(PaisID)
);

CREATE TABLE Empleados (
    EmpleadoID INT PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Email VARCHAR(150) UNIQUE NOT NULL,
    SucursalID INT NOT NULL,
    FechaIngreso DATE NOT NULL,
    Cargo VARCHAR(100),
    Activo BOOLEAN NOT NULL,
    CONSTRAINT fk_empleado_sucursal FOREIGN KEY (SucursalID) REFERENCES Sucursales(SucursalID)
);

CREATE TABLE Clientes (
    ClienteID INT PRIMARY KEY,
    Nombre VARCHAR(100),
    Apellido VARCHAR(100),
    Email VARCHAR(150),
    Telefono VARCHAR(20),
    PaisID INT,
    Ciudad VARCHAR(100),
    TipoClienteID INT,
    FechaRegistro DATE,
    Activo INT
);

CREATE TABLE Productos (
    ProductoID INT PRIMARY KEY,
    CodigoProducto VARCHAR(50),
    NombreProducto VARCHAR(150),
    CategoriaID INT,
    Precio DECIMAL(10, 2),
    Stock INT,
    Descripcion TEXT,
    Activo INT
);

CREATE TABLE Pedidos (
    PedidoID INT PRIMARY KEY,
    ClienteID INT,
    SucursalID INT,
    EmpleadoID INT,
    FechaPedido TIMESTAMP,
    Estado VARCHAR(50),
    Total DECIMAL(10, 2),
    Notas TEXT,
    CONSTRAINT fk_cliente FOREIGN KEY (ClienteID) REFERENCES Clientes(ClienteID)
);

CREATE TABLE DetallePedidos (
    DetalleID INT PRIMARY KEY,
    PedidoID INT,
    ProductoID INT,
    Cantidad INT,
    PrecioUnitario DECIMAL(10, 2),
    CONSTRAINT fk_pedido FOREIGN KEY (PedidoID) REFERENCES Pedidos(PedidoID),
    CONSTRAINT fk_producto FOREIGN KEY (ProductoID) REFERENCES Productos(ProductoID)
);


-- ---------------------------------------------------------------------
-- PARTE 2. Importación de los CSV (pgAdmin → Import/Export Data)
--   Opciones: Header = sí, Encoding = UTF8, Delimiter = ",", Quote = '"'
--   "NOT NULL columns" y "NULL columns": dejar VACÍAS.
--   Orden por claves foráneas:
--     paises, categorias, tiposcliente → sucursales → empleados, clientes,
--     productos → pedidos → detallepedidos
-- Comprobación (resultado del 2026-12-10):
--   12 / 8 / 4 / 20 / 40 / 100 / 39 / 200 / 597
-- ---------------------------------------------------------------------
SELECT 'paises' AS tabla, count(*) FROM paises
UNION ALL SELECT 'categorias',     count(*) FROM categorias
UNION ALL SELECT 'tiposcliente',   count(*) FROM tiposcliente
UNION ALL SELECT 'sucursales',     count(*) FROM sucursales
UNION ALL SELECT 'empleados',      count(*) FROM empleados
UNION ALL SELECT 'clientes',       count(*) FROM clientes
UNION ALL SELECT 'productos',      count(*) FROM productos
UNION ALL SELECT 'pedidos',        count(*) FROM pedidos
UNION ALL SELECT 'detallepedidos', count(*) FROM detallepedidos;


-- ---------------------------------------------------------------------
-- PARTE 3. Correcciones con ALTER TABLE (clase 10), sin perder datos.
-- Antes se comprobó que los datos cumplen todo: no hay referencias rotas,
-- NULL en clientes ni emails repetidos, y activo = 1 en todas las filas.
-- Va dentro de una transacción: si algo falla, no se aplica nada.
-- ✅ Aplicado en pgAdmin el 2026-12-10: 10 FK; activo BOOLEAN en las 4 tablas.
-- ---------------------------------------------------------------------
BEGIN;

-- 3a. Las 5 claves foráneas que faltaban
ALTER TABLE clientes  ADD CONSTRAINT fk_cliente_pais       FOREIGN KEY (paisid)        REFERENCES paises(paisid);
ALTER TABLE clientes  ADD CONSTRAINT fk_cliente_tipo       FOREIGN KEY (tipoclienteid) REFERENCES tiposcliente(tipoclienteid);
ALTER TABLE productos ADD CONSTRAINT fk_producto_categoria FOREIGN KEY (categoriaid)   REFERENCES categorias(categoriaid);
ALTER TABLE pedidos   ADD CONSTRAINT fk_pedido_sucursal    FOREIGN KEY (sucursalid)    REFERENCES sucursales(sucursalid);
ALTER TABLE pedidos   ADD CONSTRAINT fk_pedido_empleado    FOREIGN KEY (empleadoid)    REFERENCES empleados(empleadoid);

-- 3b. "activo" de INT a BOOLEAN, como en sucursales y empleados (1 → true, 0 → false)
ALTER TABLE clientes  ALTER COLUMN activo TYPE BOOLEAN USING activo::BOOLEAN;
ALTER TABLE productos ALTER COLUMN activo TYPE BOOLEAN USING activo::BOOLEAN;

-- 3c. Clientes: obligatorios y email único, igual que en empleados
ALTER TABLE clientes ALTER COLUMN nombre        SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN apellido      SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN email         SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN paisid        SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN tipoclienteid SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN fecharegistro SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN activo        SET NOT NULL;
ALTER TABLE clientes ADD CONSTRAINT clientes_email_unico UNIQUE (email);

COMMIT;

-- Verificación: deben salir 10 claves foráneas
SELECT conrelid::regclass AS tabla, conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE contype = 'f'
ORDER BY 1;
