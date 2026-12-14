---
title: Guía de la demo en vivo del TP6 (GridDB)

---

# Guía de comandos

Se ejecutan en este orden desde la carpeta TP6 del repositorio. Cada comando dice qué hace. Probar toda la secuencia antes de la defensa.

## Preparación (antes de la demo)

Levantar el contenedor de GridDB en la carpeta ex5-1:
```bash
docker compose up -d 
```

Borrar las tablas por si quedaron de un ensayo anterior:
```bash
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 01_limpiar.sql
```

## Paso 1. Cargar el modelo

Crear socio y asistencia desde los JSON y cargar los CSV:
```bash
docker exec -u gsadm griddb_server bash /scripts/importar.sh
```

## Entrar a la consola de GridDB (gs_sh)

Abrir gs_sh dentro del contenedor (se borra antes el .gsshrc, que hace que tarde unos 45 segundos):
```bash
docker exec -it -u gsadm griddb_server bash -c 'rm -f $HOME/.gsshrc; gs_sh'
```

Ya dentro de gs_sh, conectarse al clúster. Son las mismas líneas de scripts/conexion.gsh, se pegan una por una:
```
setcluster cl dockerGridDB FIXED_LIST 172.28.0.10:10001
setclustersql cl dockerGridDB FIXED_LIST 172.28.0.10:20001
setuser admin admin
connect $cl
```

De acá en adelante todo se escribe dentro de gs_sh.

## Paso 2. Mostrar el modelo

Ver la definición de socio:
```
showcontainer socio
```

Ver la definición de asistencia:
```
showcontainer asistencia
```

## Paso 3. Consultar

Listar los socios:
```
select * from socio;
get
```

## Paso 4. Insertar

Cargar una asistencia nueva de Ana:
```
insert into asistencia values (TIMESTAMP('2026-08-07T23:00:00Z'), 'DNI', '30000004', 'Voley', 'Adultos', 'Presente');
```

Ver que quedó cargada:
```
select * from asistencia where nro_dni = '30000004';
get
```

Repetir el mismo INSERT para mostrar el error de clave primaria:
```
insert into asistencia values (TIMESTAMP('2026-08-07T23:00:00Z'), 'DNI', '30000004', 'Voley', 'Adultos', 'Presente');
```

## Paso 5. Actualizar

Subir a 3 las ausencias consecutivas de Ana:
```
update socio set ausencias_consecutivas = 3 where tipo_dni = 'DNI' and nro_dni = '30000004';
```

Ver el cambio:
```
select nombre, ausencias_consecutivas from socio where nro_dni = '30000004';
get
```

## Paso 6. Eliminar

Mostrar primero las asistencias de Martín Sosa:
```
select * from asistencia where nro_dni = '30000001';
get
```

Borrar a Martín de socio:
```
delete from socio where tipo_dni = 'DNI' and nro_dni = '30000001';
```

Volver a consultar sus asistencias (siguen estando, no hay claves foráneas):
```
select * from asistencia where nro_dni = '30000001';
get
```

## Paso 7. Consulta con JOIN

Quién faltó y a qué clase:
```
select s.nombre, s.apellido, a.fecha_hora, a.disciplina, a.estado_asistencia from socio s join asistencia a on s.tipo_dni = a.tipo_dni and s.nro_dni = a.nro_dni where a.estado_asistencia <> 'Presente' order by a.fecha_hora;
get
```

Salir de gs_sh:
```
exit
```


## Plan B si algo falla en vivo
- Si gs_sh no responde, se pueden correr los scripts del repositorio, que ya traen las mismas consultas y modificaciones:

```bash
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 03_consultas.sql
```

```bash
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 04_modificaciones.sql
```

- Si falla todo, mostrar la grabación del ensayo.

## Antes de la defensa, probar
- Que showcontainer funcione igual que en la figura del informe.
- Que el INSERT repetido dé el error de clave primaria (en el informe salió CON_PUT_ROW_OPTION_INVALID).
- Cuánto tarda todo. Tiene que entrar en 7 a 10 minutos.
- Grabar un ensayo completo por si falla en vivo.

## 🔗 Relacionado
- [[enunciado-tp6-lab]]
- [[informe-tp6-avance-lab]]
- [[griddb]]
