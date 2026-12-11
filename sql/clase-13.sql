-- =====================================================================
-- Clase 13 — UPDATE: cómo actualizar datos en SQL
-- Motor: PostgreSQL. Pensado para pegarlo COMPLETO en OneCompiler y darle Run.
-- =====================================================================

-- 0. Preparación (MÍA, no del profe) -------------------------------------
-- clientes: la tabla de la clase 8, con los 3 primeros clientes de 06_Clientes.csv.
-- Ojo: en la clase, el cliente 1 es "María González"; en el CSV es Martín García.
CREATE TABLE clientes (
    cliente_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre             TEXT         NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    telefono           VARCHAR(20),
    fecha_registro     DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo             BOOLEAN      NOT NULL DEFAULT TRUE,
    tipo_cliente_id    INTEGER      NOT NULL
);

INSERT INTO clientes (nombre, correo_electronico, telefono, fecha_registro, tipo_cliente_id) VALUES
    ('Martín García',     'martín.garcía1@email.com',     '+12995325681', '2022-11-17', 2),
    ('Florencia López',   'florencia.lópez2@email.com',   '+02965233690', '2024-03-08', 3),
    ('Santiago Martínez', 'santiago.martínez3@email.com', '+07952834131', '2023-08-20', 4);

-- productos: versión mínima con los nombres de columna que usa la clase, y precios del CSV.
CREATE TABLE productos (
    producto_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       TEXT          NOT NULL,
    categoria_id INTEGER       NOT NULL,
    precio       NUMERIC(10,2) NOT NULL
);

INSERT INTO productos (nombre, categoria_id, precio) VALUES
    ('Laptop HP ProBook 450',    1, 2299.99),
    ('Monitor Dell 24 FHD',      1,  389.99),
    ('Smartphone Samsung A55',   1,  599.99),
    ('Zapatillas Nike Air Max',  2,  129.99),
    ('Café Origen Etiopía 250g', 4,   14.99);


-- 1. UPDATE básico (profe) -----------------------------------------------
UPDATE clientes SET activo = false WHERE cliente_id = 1;   -- → UPDATE 1
SELECT * FROM clientes WHERE cliente_id = 1;


-- 2. Varias columnas a la vez (profe) ------------------------------------
--    Va contra la normalización (apellidos dentro de "nombre"), ver apuntes punto 8.
UPDATE clientes
SET nombre = 'Martín García Reyes', activo = true
WHERE cliente_id = 1;


-- 3. UPDATE con RETURNING (profe) ----------------------------------------
UPDATE productos
SET precio = precio * 1.10
WHERE categoria_id = 1
RETURNING producto_id, nombre, precio;
-- → 3 filas: 2529.99 / 428.99 / 659.99. Las zapatillas y el café NO cambian.


-- =====================================================================
-- Desafío parte 1: correo y teléfono de UN cliente, verificado con RETURNING
-- =====================================================================
UPDATE clientes
SET correo_electronico = 'florencia.lopez@nuevo.com',
    telefono           = '+56911112222'
WHERE cliente_id = 2
RETURNING cliente_id, nombre, correo_electronico, telefono;
-- → UPDATE 1 y RETURNING devuelve 1 sola fila: solo cambió Florencia


-- =====================================================================
-- Desafío parte 2: UPDATE SIN WHERE en una tabla de prueba
-- =====================================================================
CREATE TABLE test_update (
    id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    texto TEXT
);
INSERT INTO test_update (texto) VALUES ('uno'), ('dos'), ('tres');

UPDATE test_update SET texto = 'ups';   -- SIN WHERE → UPDATE 3
SELECT * FROM test_update;              -- las 3 filas dicen 'ups'


-- =====================================================================
-- Mis pruebas (no son del profe)
-- =====================================================================

-- 4. El mismo error, pero con red de seguridad
BEGIN;
UPDATE productos SET precio = 0;   -- sin WHERE → UPDATE 5. ¡Todo gratis!
SELECT * FROM productos;
ROLLBACK;                          -- se deshace
SELECT * FROM productos;           -- precios intactos

-- 5. "= NULL" no encuentra nada; "IS NULL" sí
INSERT INTO clientes (nombre, correo_electronico, tipo_cliente_id)
VALUES ('Sin Teléfono', 'sin.tel@email.com', 1);

UPDATE clientes SET activo = false WHERE telefono = NULL  RETURNING cliente_id;   -- → UPDATE 0
UPDATE clientes SET activo = false WHERE telefono IS NULL RETURNING cliente_id;   -- → UPDATE 1

-- 6. El aumento no es idempotente: si lo repites, sube otra vez
UPDATE productos SET precio = precio * 1.10 WHERE producto_id = 1 RETURNING precio;  -- 2782.99

-- 7. UPDATE que viola una restricción → falla y no cambia nada
--    ERROR: duplicate key value violates unique constraint "clientes_correo_electronico_key"
-- UPDATE clientes SET correo_electronico = 'martín.garcía1@email.com' WHERE cliente_id = 3;
