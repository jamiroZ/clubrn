# 04 - Pruebas de lo que (segun la documentacion) NO existe. Capturar cada resultado para la Tabla 4.
# Cada sentencia puede fallar: eso es lo esperado. Anotar el mensaje real, no el que se supone aqui.
setnode node1 172.28.0.10 10040
setcluster cluster1 dockerGridDB 172.28.0.10:10001
setuser admin admin
connect $cluster1

# (a) Clave foranea
sql CREATE TABLE prueba_fk (id INTEGER PRIMARY KEY, id_socio STRING, FOREIGN KEY (id_socio) REFERENCES socio (id_socio));

# (b) CHECK / dominio
sql CREATE TABLE prueba_check (id INTEGER PRIMARY KEY, ausencias INTEGER CHECK (ausencias >= 0));
sql CREATE DOMAIN tipo_dni_dominio AS STRING;

# (c) Trigger
sql CREATE TRIGGER trg_prueba AFTER INSERT ON asistencia FOR EACH ROW EXECUTE PROCEDURE f();

# (d) Vista
sql CREATE VIEW v_ausentes AS SELECT * FROM asistencia WHERE estado = 'Ausente';

# (e) Integridad referencial NO impuesta: asistencia de un socio inexistente (se espera que ENTRE)
sql INSERT INTO asistencia VALUES ('X-FANTASMA','SOCIO_INEXISTENTE',TIMESTAMP('2026-09-01T10:00:00Z'),'Voley','Adultos','Presente');
sql SELECT * FROM asistencia WHERE id_socio = 'SOCIO_INEXISTENTE';
sql DELETE FROM asistencia WHERE id_asistencia = 'X-FANTASMA';

# (f) Clave duplicada en la coleccion: observar si falla o sobrescribe
sql INSERT INTO socio VALUES ('DNI30000001','DNI','30000001','Duplicado','Prueba',TIMESTAMP('1990-03-15T00:00:00Z'),true,true,TIMESTAMP('2016-03-10T00:00:00Z'),0,'Voley');
sql SELECT nombre FROM socio WHERE id_socio = 'DNI30000001';

# (g) Serie temporal: varios socios en el mismo instante chocan con la clave TIMESTAMP
sql DROP TABLE IF EXISTS asistencia_ts;
sql CREATE TABLE asistencia_ts (fecha_hora TIMESTAMP PRIMARY KEY, id_socio STRING, estado STRING) USING TIMESERIES;
sql INSERT INTO asistencia_ts VALUES (TIMESTAMP('2026-08-04T20:00:00Z'),'DNI30000001','Presente');
sql INSERT INTO asistencia_ts VALUES (TIMESTAMP('2026-08-04T20:00:00Z'),'DNI30000004','Ausente');
sql SELECT * FROM asistencia_ts;
sql DROP TABLE asistencia_ts;
