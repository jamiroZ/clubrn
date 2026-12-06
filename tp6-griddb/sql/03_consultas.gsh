# 03 - Consultas, update y delete (demo en vivo: insertar, actualizar, eliminar, consultar)
setnode node1 172.28.0.10 10040
setcluster cluster1 dockerGridDB 172.28.0.10:10001
setuser admin admin
connect $cluster1

# SELECT simple y con filtro
sql SELECT * FROM socio;
sql SELECT nombre, apellido, ausencias_consecutivas FROM socio WHERE ausencias_consecutivas >= 3 ORDER BY ausencias_consecutivas DESC;

# Rango de tiempo (lo que GridDB hace bien)
sql SELECT * FROM asistencia WHERE fecha_hora >= TIMESTAMP('2026-08-04T00:00:00Z') AND fecha_hora < TIMESTAMP('2026-08-05T00:00:00Z');

# Agregacion
sql SELECT estado, COUNT(*) AS cantidad FROM asistencia GROUP BY estado;

# JOIN socio-asistencia (en el relacional esto se apoya en una FK; aqui es solo una columna comun)
sql SELECT s.nombre, s.apellido, a.fecha_hora, a.estado FROM socio s JOIN asistencia a ON s.id_socio = a.id_socio ORDER BY a.fecha_hora;

# UPDATE: Marina pasa de 5 a 6 ausencias
sql UPDATE socio SET ausencias_consecutivas = 6 WHERE id_socio = 'PASAPORTE30000008';
sql SELECT id_socio, ausencias_consecutivas FROM socio WHERE id_socio = 'PASAPORTE30000008';

# DELETE: se borra una asistencia
sql DELETE FROM asistencia WHERE id_asistencia = 'P1-DNI30000005';
sql SELECT COUNT(*) FROM asistencia;
