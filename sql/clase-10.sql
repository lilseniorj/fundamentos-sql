-- =====================================================================
-- Clase 10 — ALTER TABLE: cómo modificar tablas sin perder datos
-- Motor: PostgreSQL. Pensado para pegarlo COMPLETO en OneCompiler y darle Run.
-- =====================================================================

-- 0. Preparación (MÍA, no del profe): el resumen no muestra el CREATE de empleados_demo.
--    Solo se sabe que tenía una columna "cargo". Los 3 empleados son los primeros del CSV.
CREATE TABLE empleados_demo (
    empleado_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      TEXT NOT NULL,
    cargo       TEXT
);

INSERT INTO empleados_demo (nombre, cargo) VALUES
    ('Carlos García', 'Gerente de Sucursal'),
    ('María López',   'Jefe de Ventas'),
    ('Juan Martínez', 'Vendedor Senior');


-- 1. Agregar columnas (profe) --------------------------------------------
ALTER TABLE empleados_demo ADD COLUMN email TEXT;
ALTER TABLE empleados_demo ADD COLUMN fecha_ingreso DATE NOT NULL DEFAULT CURRENT_DATE;
ALTER TABLE empleados_demo ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;

-- Ojo: los 3 empleados quedan con fecha_ingreso = HOY (en el CSV, Carlos entró el 2020-04-01)
SELECT * FROM empleados_demo;

-- Verificar columnas
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'empleados_demo'
ORDER BY ordinal_position;


-- 2. Cambiar tipo de dato (profe) ----------------------------------------
ALTER TABLE empleados_demo ALTER COLUMN email TYPE VARCHAR(100);


-- 3. Obligatoriedad (profe) ----------------------------------------------
ALTER TABLE empleados_demo ALTER COLUMN email DROP NOT NULL;   -- email ya aceptaba NULL: no cambia nada


-- 4. Renombrar columna (profe) -------------------------------------------
ALTER TABLE empleados_demo RENAME COLUMN cargo TO puesto;


-- 5. Restricción con nombre (profe) --------------------------------------
-- Funciona aunque los 3 tengan email NULL: UNIQUE permite varios NULL (clase 8)
ALTER TABLE empleados_demo ADD CONSTRAINT email_unico UNIQUE (email);


-- 6. DROP (profe): irreversible una vez confirmado -----------------------
ALTER TABLE empleados_demo DROP CONSTRAINT email_unico;
ALTER TABLE empleados_demo DROP COLUMN activo;


-- 7. Renombrar la tabla (profe) ------------------------------------------
ALTER TABLE empleados_demo RENAME TO empleados_v2;

SELECT * FROM empleados_v2;   -- columnas: empleado_id, nombre, puesto, email, fecha_ingreso


-- =====================================================================
-- Mis pruebas (no son del profe)
-- =====================================================================

-- 8. SET NOT NULL con datos vacíos → falla
--    ERROR: column "email" of relation "empleados_v2" contains null values
-- ALTER TABLE empleados_v2 ALTER COLUMN email SET NOT NULL;

-- 9. ADD COLUMN NOT NULL sin DEFAULT en una tabla con filas → falla
--    ERROR: column "celular" of relation "empleados_v2" contains null values
-- ALTER TABLE empleados_v2 ADD COLUMN celular VARCHAR(20) NOT NULL;

-- 10. "Control Z" con transacción: el DROP se deshace con ROLLBACK
BEGIN;
ALTER TABLE empleados_v2 DROP COLUMN puesto;
SELECT * FROM empleados_v2;   -- ya no aparece "puesto"
ROLLBACK;
SELECT * FROM empleados_v2;   -- "puesto" volvió, con sus datos

-- 11. Cambio de tipo que necesita USING
CREATE TABLE precios_texto (precio TEXT);
INSERT INTO precios_texto VALUES ('2299.99'), ('389.99');
-- Sin USING → ERROR: column "precio" cannot be cast automatically to type numeric
-- ALTER TABLE precios_texto ALTER COLUMN precio TYPE NUMERIC(10,2);
ALTER TABLE precios_texto ALTER COLUMN precio TYPE NUMERIC(10,2) USING precio::NUMERIC;
SELECT * FROM precios_texto;


-- =====================================================================
-- Desafío del profe: sobre la tabla clientes de la clase 8
-- =====================================================================
CREATE TABLE clientes (
    cliente_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre             TEXT         NOT NULL,
    correo_electronico VARCHAR(100) NOT NULL UNIQUE,
    telefono           VARCHAR(20),
    fecha_registro     DATE         NOT NULL DEFAULT CURRENT_DATE,
    activo             BOOLEAN      NOT NULL DEFAULT TRUE,
    tipo_cliente_id    INTEGER      NOT NULL
);

ALTER TABLE clientes ADD COLUMN fecha_nacimiento DATE;               -- 1. agregar
ALTER TABLE clientes RENAME COLUMN fecha_nacimiento TO nacimiento;   -- 2. renombrar
ALTER TABLE clientes DROP COLUMN nacimiento;                         -- 3. eliminar

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'clientes'
ORDER BY ordinal_position;   -- ya no debe aparecer "nacimiento"
