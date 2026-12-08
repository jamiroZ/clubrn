-- Cada sentencia de abajo se ESPERA que falle o se comporte distinto a PostgreSQL.
-- Guardar el mensaje de error (captura) para la Tabla 4 del informe.
drop table if exists t_fk;
drop table if exists t_check;
drop table if exists t_default;
drop table if exists asistencia_ts;
-- A. Clave foranea
create table t_fk (id INTEGER PRIMARY KEY, nro_dni STRING REFERENCES socio(nro_dni));

-- B. CHECK
create table t_check (id INTEGER PRIMARY KEY, monto DOUBLE CHECK (monto >= 0));

-- C. DEFAULT
create table t_default (id INTEGER PRIMARY KEY, ausencias SHORT DEFAULT 0);

-- D. CREATE DOMAIN
create domain monto_dominio as double check (value >= 0);

-- E. TRIGGER
create trigger tr_ausencias after insert on asistencia for each row execute procedure f();

-- F. Clave primaria duplicada en coleccion (se espera error)
insert into socio values ('CI','30000007','Otro','Duplicado',TIMESTAMP('1980-01-12T00:00:00Z'),true,true,TIMESTAMP('2017-04-20T00:00:00Z'),0,'Activo','Voley');

-- G. Serie temporal: la clave es solo el TIMESTAMP
create table asistencia_ts (fecha_hora TIMESTAMP PRIMARY KEY, nro_dni STRING, estado_asistencia STRING) using timeseries;
insert into asistencia_ts values (TIMESTAMP('2026-08-04T23:00:00Z'), '30000001', 'Presente');

-- H. Dos socios en el mismo instante: Error, sobrescribe, o ignora? No asumir: observar
insert into asistencia_ts values (TIMESTAMP('2026-08-04T23:00:00Z'), '30000004', 'Ausente');
select * 
from asistencia_ts;

-- I. Insertar asistencia de un socio que no existe (sin FK deberia aceptarlo)
insert into asistencia values (TIMESTAMP('2026-08-10T20:00:00Z'), 'DNI', '99999999', 'Voley', 'Adultos', 'Presente');
select * 
from asistencia 
where nro_dni = '99999999';

delete 
from asistencia 
where nro_dni = '99999999';
