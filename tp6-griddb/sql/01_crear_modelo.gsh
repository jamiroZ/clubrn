# 01 - Crear el modelo (GridDB no tiene DATE: las fechas son TIMESTAMP)
# Cabecera de conexion: VERIFICAR contra `gs_sh` -> `help setcluster` (ver README, seccion "Conexion")
setnode node1 172.28.0.10 10040
setcluster cluster1 dockerGridDB 172.28.0.10:10001
setuser admin admin
connect $cluster1

# Coleccion socio: una fila por socio, disciplina desnormalizada (no hay FK ni JOIN obligatorio)
sql DROP TABLE IF EXISTS asistencia;
sql DROP TABLE IF EXISTS socio;
sql CREATE TABLE socio (id_socio STRING PRIMARY KEY, tipo_dni STRING, nro_dni STRING, nombre STRING, apellido STRING, fecha_nacimiento TIMESTAMP, es_federado BOOL, ddj_salud BOOL, fecha_inscripcion_club TIMESTAMP, ausencias_consecutivas INTEGER, disciplina STRING);

# Coleccion asistencia: clave propia porque varios socios comparten el mismo instante de clase
sql CREATE TABLE asistencia (id_asistencia STRING PRIMARY KEY, id_socio STRING, fecha_hora TIMESTAMP, disciplina STRING, categoria STRING, estado STRING);

# Indices (en GridDB el indice se declara con CREATE INDEX)
sql CREATE INDEX idx_asistencia_socio ON asistencia (id_socio);
sql CREATE INDEX idx_asistencia_fecha ON asistencia (fecha_hora);

# Verificacion
sql SELECT * FROM "#tables";
