-- UPDATE: Ana falto a la clase del 04/08, sube a 3 ausencias consecutivas
update socio set ausencias_consecutivas = 3 
where tipo_dni = 'DNI' and nro_dni = '30000004';

select nombre, ausencias_consecutivas 
from socio 
where nro_dni = '30000004';

-- UPDATE: cambio de estado de Sofia (en PostgreSQL esto era una fila nueva en estado_socio)
update socio 
set estado_actual = 'Activo' 
where tipo_dni = 'DNI' and nro_dni = '30000006';

-- DELETE: borrar la asistencia justificada de Pablo
delete 
from asistencia 
where tipo_dni = 'DNI' and nro_dni = '30000010';

select count(*) 
from asistencia;

-- DELETE: borrar un socio NO borra sus asistencias (no hay FK ni ON DELETE CASCADE)
delete 
from socio 
where tipo_dni = 'DNI' and nro_dni = '30000001';

select * 
from asistencia 
where nro_dni = '30000001';
