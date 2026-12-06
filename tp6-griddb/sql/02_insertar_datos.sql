

-- GENERADO por tools/generar_inserts.py desde data/*.csv. No editar a mano.
insert into socio values ('DNI', '30000001', 'Martin', 'Sosa', TIMESTAMP('1990-03-15T00:00:00Z'), true, true, TIMESTAMP('2016-03-10T00:00:00Z'), 0, 'Activo', 'Voley');
insert into socio values ('DNI', '30000002', 'Laura', 'Fernandez', TIMESTAMP('1988-07-22T00:00:00Z'), false, true, TIMESTAMP('2018-08-01T00:00:00Z'), 1, 'Becado', 'Handball');
insert into socio values ('DNI', '30000004', 'Ana', 'Ferreyra', TIMESTAMP('1992-05-10T00:00:00Z'), false, true, TIMESTAMP('2019-02-05T00:00:00Z'), 2, 'Activo', 'Voley');
insert into socio values ('DNI', '30000005', 'Tomas', 'Ruiz', TIMESTAMP('2015-04-20T00:00:00Z'), true, true, TIMESTAMP('2024-03-10T00:00:00Z'), 0, 'Activo', 'Voley');
insert into socio values ('DNI', '30000006', 'Sofia', 'Vera', TIMESTAMP('2011-09-05T00:00:00Z'), false, true, TIMESTAMP('2023-05-15T00:00:00Z'), 0, 'Pendiente de alta', 'Handball');
insert into socio values ('CI', '30000007', 'Jorge', 'Alvarez', TIMESTAMP('1980-01-12T00:00:00Z'), true, true, TIMESTAMP('2017-04-20T00:00:00Z'), 0, 'Activo', 'Voley|Handball');
insert into socio values ('PASAPORTE', '30000008', 'Marina', 'Duarte', TIMESTAMP('1983-06-18T00:00:00Z'), false, true, TIMESTAMP('2020-06-01T00:00:00Z'), 5, 'No activo', 'Handball');
insert into socio values ('DNI', '30000010', 'Pablo', 'Ledesma', TIMESTAMP('1995-08-08T00:00:00Z'), false, true, TIMESTAMP('2022-09-12T00:00:00Z'), 3, 'Activo', 'Voley');
insert into socio values ('DNI', '30000011', 'Nicolas', 'Ibarra', TIMESTAMP('1997-12-03T00:00:00Z'), false, false, TIMESTAMP('2026-08-20T00:00:00Z'), 0, 'Socio potencial', NULL);
select count(*) from socio;


insert into asistencia values (TIMESTAMP('2026-08-03T20:00:00Z'), 'DNI', '30000005', 'Voley', 'Infantiles', 'Presente');
insert into asistencia values (TIMESTAMP('2026-08-04T23:00:00Z'), 'DNI', '30000001', 'Voley', 'Adultos', 'Presente');
insert into asistencia values (TIMESTAMP('2026-08-04T23:00:00Z'), 'DNI', '30000004', 'Voley', 'Adultos', 'Ausente');
insert into asistencia values (TIMESTAMP('2026-08-04T23:00:00Z'), 'CI', '30000007', 'Voley', 'Adultos', 'Presente');
insert into asistencia values (TIMESTAMP('2026-08-04T23:00:00Z'), 'DNI', '30000010', 'Voley', 'Adultos', 'Ausente justificado');
insert into asistencia values (TIMESTAMP('2026-08-05T21:30:00Z'), 'DNI', '30000006', 'Handball', 'Juveniles', 'Presente');
insert into asistencia values (TIMESTAMP('2026-08-06T23:00:00Z'), 'DNI', '30000002', 'Handball', 'Adultos', 'Presente');
insert into asistencia values (TIMESTAMP('2026-08-06T23:00:00Z'), 'PASAPORTE', '30000008', 'Handball', 'Adultos', 'Ausente');
insert into asistencia values (TIMESTAMP('2026-08-06T23:00:00Z'), 'CI', '30000007', 'Handball', 'Adultos', 'Presente');
select count(*) from asistencia;
