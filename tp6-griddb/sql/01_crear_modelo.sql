-- Cada sentencia va en UNA sola linea y termina con ";" (gs_sh las ejecuta una por una).
drop table if exists asistencia;
drop table if exists socio;
create table socio (
    tipo_dni STRING, 
    nro_dni STRING, 
    nombre STRING NOT NULL, 
    apellido STRING NOT NULL, 
    fecha_nacimiento TIMESTAMP NOT NULL, 
    es_federado BOOL NOT NULL, 
    ddj_salud BOOL NOT NULL, 
    fecha_inscripcion_club TIMESTAMP NOT NULL, 
    ausencias_consecutivas SHORT NOT NULL, 
    estado_actual STRING, disciplinas STRING, 
    PRIMARY KEY (tipo_dni, nro_dni)
);
create table asistencia (
    fecha_hora TIMESTAMP, 
    tipo_dni STRING, 
    nro_dni STRING, 
    disciplina STRING NOT NULL, 
    categoria STRING NOT NULL, 
    estado_asistencia STRING NOT NULL, 
    PRIMARY KEY (fecha_hora, tipo_dni, nro_dni)
);

create index idx_asistencia_estado on asistencia (estado_asistencia);
