-- =====================================================================
-- Clase 08 — CREATE TABLE con claves primarias y restricciones
-- Motor: PostgreSQL. Las sentencias de las secciones 1 a 4 son las del profe.
-- =====================================================================

-- 1. Tabla con los tipos de datos básicos --------------------------------
CREATE TABLE demo_tipos (
    id            INTEGER,
    nombre        TEXT,
    precio        NUMERIC(10,2),   -- 10 dígitos en total, 2 decimales
    activo        BOOLEAN,
    fecha_ingreso DATE,
    creado_en     TIMESTAMP        -- fecha + hora
);

INSERT INTO demo_tipos
VALUES (1, 'Producto Demo', 29.99, TRUE, '2024-01-15', '2024-01-15 10:30:00');

SELECT * FROM demo_tipos;


-- 2. Llave primaria: forma 1, SERIAL (solo existe en PostgreSQL) ---------
CREATE TABLE ejemplo_serial (
    id     SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL
);


-- 3. Llave primaria: forma 2, IDENTITY (estándar SQL, la recomendada) ----
CREATE TABLE ejemplo_identity (
    id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL
);


-- 4. Tabla clientes con restricciones (versión de la clase) --------------
CREATE TABLE clientes (
    cliente_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre             TEXT         NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    telefono           VARCHAR(20),                          -- opcional
    fecha_registro     DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo             BOOLEAN      NOT NULL DEFAULT TRUE,
    tipo_cliente_id    INTEGER      NOT NULL                 -- será clave FORÁNEA (clase 9)
);

-- Ver columnas, tipos, si aceptan NULL y sus valores por defecto
SELECT table_name, column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;


-- =====================================================================
-- Mis pruebas (no son del profe). Para correrlas en OneCompiler (onecompiler.com/postgresql),
-- pega el archivo completo: cada "Run" parece empezar con una base vacía, así que los CREATE
-- tienen que ir en el mismo bloque.
-- =====================================================================

-- 5. Ver las restricciones (PRIMARY KEY, UNIQUE). columns no las muestra.
SELECT tc.table_name, tc.constraint_type, kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
  ON tc.constraint_name = kcu.constraint_name
WHERE tc.table_schema = 'public'
ORDER BY tc.table_name;

-- 6. INSERT correcto: nombrar columnas y dejar que los DEFAULT trabajen
INSERT INTO clientes (nombre, correo_electronico, tipo_cliente_id)
VALUES ('Ignacio', 'ignacio.díaz77@email.com', 1);

SELECT * FROM clientes;   -- cliente_id = 1, fecha_registro = hoy, activo = true, telefono = NULL

-- 7. Errores esperados (descomentar de a uno para verlos)

-- 7a. UNIQUE: correo repetido
--     ERROR: duplicate key value violates unique constraint "clientes_correo_electronico_key"
-- INSERT INTO clientes (nombre, correo_electronico, tipo_cliente_id)
-- VALUES ('Otro', 'ignacio.díaz77@email.com', 2);

-- 7b. NOT NULL: falta el correo
--     ERROR: null value in column "correo_electronico" ... violates not-null constraint
-- INSERT INTO clientes (nombre, tipo_cliente_id) VALUES ('Sin correo', 1);

-- 7c. GENERATED ALWAYS: no se puede escribir el id a mano
--     ERROR: cannot insert a non-DEFAULT value into column "cliente_id"
-- INSERT INTO clientes (cliente_id, nombre, correo_electronico, tipo_cliente_id)
-- VALUES (99, 'Manual', 'manual@email.com', 1);

-- 7d. NUMERIC(10,2): el número no cabe (más de 8 dígitos enteros)
--     ERROR: numeric field overflow
-- INSERT INTO demo_tipos (id, precio) VALUES (2, 123456789.00);
