-- 1. Todos los socios
select * 
from socio;

-- 2. Socios con 3 o mas ausencias consecutivas
select nombre, apellido, ausencias_consecutivas 
from socio 
where ausencias_consecutivas >= 3;

-- 3. Asistencias registradas el 2026-08-04 (en UTC; las clases son hora local UTC-3)
select * 
from asistencia 
where fecha_hora >= TIMESTAMP('2026-08-04T00:00:00Z') and fecha_hora < TIMESTAMP('2026-08-05T00:00:00Z');

-- 4. Cantidad de registros por estado de asistencia
select estado_asistencia, count(*) 
from asistencia 
group by estado_asistencia;

-- 5. JOIN socio-asistencia: quien falto y a que clase
select s.nombre, s.apellido, a.fecha_hora, a.disciplina, a.categoria, a.estado_asistencia 
from socio s join asistencia a on s.tipo_dni = a.tipo_dni and s.nro_dni = a.nro_dni 
where a.estado_asistencia <> 'Presente' 
order by a.fecha_hora;

-- 6. Socios sin ninguna asistencia registrada
select s.nombre, s.apellido 
from socio s left join asistencia a on s.tipo_dni = a.tipo_dni and s.nro_dni = a.nro_dni 
where a.nro_dni is null;
