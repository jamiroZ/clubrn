-- Usuarios de prueba
CREATE ROLE usuario_test LOGIN PASSWORD 'usuario_a';
CREATE ROLE usuario_ LOGIN PASSWORD 'usuario_b';
INSERT INTO persona (tipo_dni, nro_dni, nombre, apellido, telefono, fecha_nacimiento, mail)
WITH RECURSIVE gs (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM gs WHERE n < 500000
)
SELECT 'DNI',
       CAST(40000000 + n AS CHAR),
       SUBSTRING(MD5(RAND()), 1, 8),
       SUBSTRING(MD5(RAND()), 1, 8),
       CONCAT('299-', LPAD(FLOOR(RAND() * 10000000), 7, '0')),
       DATE_ADD('1950-01-01', INTERVAL FLOOR(RAND() * 25550) DAY),
       CONCAT(MD5(RAND()), '@example.com')
FROM gs;
INSERT INTO socio (tipo_dni, nro_dni, es_federado, ddj_salud, fecha_inscripcion_club, ausencias_consecutivas)
SELECT
    tipo_dni,
    nro_dni,
    RAND() < 0.3,                                                                  -- ~30% federados
    RAND() < 0.9,                                                                  -- ~90% con DDJ de salud
    DATE_ADD('2015-05-07', INTERVAL FLOOR(RAND() * DATEDIFF(CURDATE(), '2015-05-07')) DAY),
    FLOOR(RAND() * 6)                                                              -- 0 a 5 ausencias
FROM persona
WHERE nro_dni BETWEEN '40000001' AND '40500000';