-- 1. Todos los socios
SELECT *
FROM socio;

-- 2. Socios con 3 o más ausencias consecutivas
SELECT nombre, apellido, ausencias_consecutivas
FROM socio
WHERE ausencias_consecutivas >= 3;

-- 3. Asistencias registradas el 2026-08-04 (en UTC; las clases son hora local UTC-3)
SELECT *
FROM asistencia
WHERE fecha_hora >= TIMESTAMP('2026-08-04T00:00:00Z')
  AND fecha_hora < TIMESTAMP('2026-08-05T00:00:00Z');

-- 4. Cantidad de registros por estado de asistencia
SELECT estado_asistencia, COUNT(*)
FROM asistencia
GROUP BY estado_asistencia;

-- 5. JOIN socio-asistencia: quién faltó y a qué clase
SELECT s.nombre, s.apellido, a.fecha_hora, a.disciplina, a.categoria, a.estado_asistencia
FROM socio s
JOIN asistencia a
    ON s.tipo_dni = a.tipo_dni
   AND s.nro_dni = a.nro_dni
WHERE a.estado_asistencia <> 'Presente'
ORDER BY a.fecha_hora;

-- 6. Socios sin ninguna asistencia registrada
SELECT s.nombre, s.apellido
FROM socio s
LEFT JOIN asistencia a
    ON s.tipo_dni = a.tipo_dni
   AND s.nro_dni = a.nro_dni
WHERE a.nro_dni IS NULL;