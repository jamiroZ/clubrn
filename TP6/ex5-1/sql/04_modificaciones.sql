-- UPDATE: Ana faltó a la clase del 04/08, sube a 3 ausencias consecutivas
UPDATE socio
SET ausencias_consecutivas = 3
WHERE tipo_dni = 'DNI'
  AND nro_dni = '30000004';

SELECT nombre, ausencias_consecutivas
FROM socio
WHERE nro_dni = '30000004';

-- UPDATE: cambio de estado de Sofía (en PostgreSQL esto era una fila nueva en estado_socio)
UPDATE socio
SET estado_actual = 'Activo'
WHERE tipo_dni = 'DNI'
  AND nro_dni = '30000006';

-- DELETE: borrar la asistencia justificada de Pablo
DELETE FROM asistencia
WHERE tipo_dni = 'DNI'
  AND nro_dni = '30000010';

SELECT COUNT(*)
FROM asistencia;

-- DELETE: borrar un socio NO borra sus asistencias (no hay FK ni ON DELETE CASCADE)
DELETE FROM socio
WHERE tipo_dni = 'DNI'
  AND nro_dni = '30000001';

SELECT *
FROM asistencia
WHERE nro_dni = '30000001';
