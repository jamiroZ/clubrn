docker exec nodo2 psql -U postgres -d clubrn -c "
SELECT 'persona' AS tabla, count(*) FROM persona WHERE nro_dni = '90000001' 
UNION ALL 
SELECT 'socio', count(*) FROM socio WHERE nro_dni = '90000001' UNION ALL 
SELECT 'planilla 8', count(*) FROM planilla_asistencia WHERE id_planilla = 8 
UNION ALL
SELECT 'detalle', count(*) FROM detalle_asistencia WHERE id_planilla = 8;"

docker exec -it nodo1 psql -U postgres -d clubrn
SELECT 'persona' AS tabla, count(*) FROM persona WHERE nro_dni = '90000001'
UNION ALL SELECT 'socio', count(*) FROM socio WHERE nro_dni = '90000001'
UNION ALL SELECT 'planilla 8', count(*) FROM planilla_asistencia WHERE id_planilla = 8
UNION ALL SELECT 'detalle', count(*) FROM detalle_asistencia WHERE id_planilla = 8;

 INSERT INTO detalle_asistencia (id_planilla, tipo_dni_socio, nro_dni_socio, estado_asistencia) VALUES (8, 'DNI', '90000001', 'Presente');

INSERT INTO detalle_asistencia (id_planilla, tipo_dni_socio, nro_dni_socio, estado_asistencia) VALUES (id_planilla, 'DNI', '90000001', 'Presente');
INSERT INTO detalle_asistencia (id_planilla, tipo_dni_socio, nro_dni_socio, estado_asistencia) VALUES (id_planilla, 'DNI', '90000001', 'Presente');

SELECT 'socio' AS tabla, count(*) FROM socio WHERE nro_dni = '90000001'
UNION ALL SELECT 'planilla 7', count(*) FROM planilla_asistencia WHERE id_planilla = 7
UNION ALL SELECT 'detalle', count(*) FROM detalle_asistencia WHERE id_planilla = 7 AND nro_dni_socio = '90000001';


docker exec nodo3 psql -U postgres -d clubrn -c "
CREATE TABLE planilla_asistencia (
id_planilla integer PRIMARY KEY, 
tipo_dni varchar(10) NOT NULL, 
nro_dni varchar(15) NOT NULL, 
sede varchar(30) NOT NULL CHECK (sede = 'Norte'), 
revisiones integer NOT NULL DEFAULT 0 CHECK (revisiones >= 0));
"
CREATE TABLE planilla_asistencia (
id_planilla integer PRIMARY KEY, 
tipo_dni varchar(10) NOT NULL, 
nro_dni varchar(15) NOT NULL, 
sede varchar(30) NOT NULL CHECK (sede = 'Norte'), 
revisiones integer NOT NULL DEFAULT 0 CHECK (revisiones >= 0));

BEGIN;
INSERT INTO persona VALUES ('DNI','40000009','Prueba','Nueve','299-0000009','2000-01-01','p9@clubrn.com');
INSERT INTO socio (tipo_dni, nro_dni, fecha_inscripcion_club) VALUES ('DNI','40000009','2026-10-29');
PREPARE TRANSACTION 'tx_ej4';
BEGIN;
INSERT INTO planilla_asistencia VALUES (300, 'DNI', '30000001', 'Norte', 0);
PREPARE TRANSACTION 'tx_ej4';
docker kill nodo3
docker ps -a --filter name=nodo3 --format "table {{.Names}}\t{{.Status}}"
docker exec nodo1 psql -U postgres -d clubrn -c "SELECT * FROM planilla_dist WHERE sede='Norte' LIMIT 5;"

docker exec nodo1 psql -U postgres -d clubrn -c "SELECT count(*) FROM planilla_dist WHERE sede='Centro';"
INSERT INTO persona VALUES ('DNI','40000009','Otro','Intruso','299-0000000','2000-01-01','otro@clubrn.com');

docker exec nodo1 psql -U postgres -d clubrn -c "SELECT locktype, relation::regclass, mode, granted, pid FROM pg_locks WHERE pid IS NULL;"
docker exec nodo1 psql -U postgres -d clubrn -c "SELECT pid, wait_event_type, wait_event, left(query,60) FROM pg_stat_activity WHERE wait_event_type='Lock';"

docker start nodo3
sleep 5
docker exec nodo3 psql -U postgres -d clubrn -c "SELECT gid, prepared FROM pg_prepared_xacts;"
docker exec nodo3 psql -U postgres -d clubrn -c "SELECT count(*) FROM planilla_asistencia WHERE id_planilla=300;"


docker exec nodo1 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
docker exec nodo3 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM planilla_asistencia WHERE id_planilla=300;"


docker exec nodo1 psql -U postgres -d clubrn -c "SELECT gid, prepared FROM pg_prepared_xacts;"
   gid   |           prepared            
---------+-------------------------------
 tx_ej4b | 2026-10-31 00:03:43.647058+00
(1 row)


docker exec nodo3 psql -U postgres -d clubrn -c "SELECT gid, prepared FROM pg_prepared_xacts;"
   gid   |           prepared            
---------+-------------------------------
 tx_ej4b | 2026-10-31 00:07:08.318036+00
(1 row)

docker exec nodo1 psql -U postgres -d clubrn -c "ROLLBACK PREPARED 'tx_ej4b';"
docker exec nodo3 psql -U postgres -d clubrn -c "ROLLBACK PREPARED 'tx_ej4b';"




docker exec nodo1 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
0
 docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
0
 docker exec nodo3 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM planilla_asistencia WHERE id_planilla=300;"
0
 docker exec nodo1 psql -U postgres -d clubrn -c "ROLLBACK PREPARED 'tx_ej4b';"
ROLLBACK PREPARED
 
 docker exec nodo3 psql -U postgres -d clubrn -c "ROLLBACK PREPARED 'tx_ej4b';"
ROLLBACK PREPARED
 
 docker exec nodo1 psql -U postgres -d clubrn -c "SELECT gid FROM pg_prepared_xacts;"
 gid 
-----
(0 rows)

 docker exec nodo3 psql -U postgres -d clubrn -c "SELECT gid FROM pg_prepared_xacts;"
 gid 
-----
(0 rows)

 docker exec nodo1 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
0
 docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM socio WHERE nro_dni='40000009';"
0
 docker exec nodo3 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM planilla_asistencia WHERE id_planilla=300;"
0


---------------


docker exec nodo1 psql -U postgres -d clubrn -c "SELECT client_addr, state, sync_state FROM pg_stat_replication;"
 client_addr |   state   | sync_state 
-------------+-----------+------------
 172.19.0.4  | streaming | async
(1 row)

 docker exec nodo1 psql -U postgres -d clubrn -Atc "SELECT pg_current_wal_lsn();"
0/3684A68
 docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT pg_last_wal_replay_lsn();"
0/3684A68
 docker kill nodo2
nodo2
 sleep 2
docker ps -a --filter name=nodo2 --format "table {{.Names}}\t{{.Status}}"
NAMES     STATUS
nodo2     Exited (137) 9 seconds ago
 docker exec nodo1 psql -U postgres -d clubrn -c "INSERT INTO persona VALUES ('DNI','40000010','Prueba','Diez','299-0000010','2000-01-01','p10@clubrn.com');"
INSERT 0 1
 docker exec nodo1 psql -U postgres -d clubrn -c "SELECT client_addr, state FROM pg_stat_replication;"
 client_addr | state 
-------------+-------
(0 rows)

docker exec nodo1 psql -U postgres -d clubrn -Atc "SELECT pg_current_wal_lsn();"
0/3685910

docker start nodo2
 
sleep 5
docker exec nodo1 psql -U postgres -d clubrn -c "SELECT client_addr, state FROM pg_stat_replication;"
docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT count(*) FROM persona WHERE nro_dni='40000010';"
docker exec nodo2 psql -U postgres -d clubrn -Atc "SELECT pg_last_wal_replay_lsn();"
docker logs --tail 15 nodo2

INSERT INTO planilla_asistencia (tipo_dni, nro_dni, sede, revisiones) VALUES ('PROF_TIPO', 'PROF_NRO', 'Centro', 1) RETURNING id_planilla;

