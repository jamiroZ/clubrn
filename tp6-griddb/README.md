# TP6 - GridDB - Club Deportivo Río Negro (Grupo 4)

Ejemplo práctico: contenedores `socio` (9 filas) y `asistencia` (9 filas), subconjunto del dominio del TP1.

## Versiones usadas (completar con lo real de cada integrante)
| Componente | Versión |
|---|---|
| GridDB servidor (imagen base) | `griddb/griddb:5.6.0-jammy` (build 5.6.0-40337 CE) |
| GridDB CLI `gs_sh` | `griddb-ce-cli` 5.7.0 (repo apt `griddb/5.7`; no existe repo 5.6) |
| Java | openjdk-17-jre-headless |
| Docker / Docker Compose | _completar (`docker --version`, `docker compose version`)_ |
| Sistema operativo | _completar_ |
| Python (solo para regenerar INSERT) | 3.x |

## Nota sobre la CLI
La imagen oficial trae solo el servidor. El `Dockerfile` agrega `gs_sh`. Los scripts se conectan con `FIXED_LIST` a `172.28.0.10` (puertos 10001 y 20001).

## Estructura
```
docker-compose.yml
sql/    01_crear_modelo.sql  02_insertar_datos.sql  03_consultas.sql  04_modificaciones.sql  05_pruebas_limites.sql
data/   socio.csv  asistencia.csv
scripts/ conexion.gsh  ejecutar.sh
tools/  generar_inserts.py
```
Las fechas están en UTC. Las clases son en hora local (UTC-3), por eso 17:00 figura como `20:00Z`.
Cada sentencia SQL va en una sola línea porque `gs_sh` las ejecuta una por una.

## Orden de ejecución (parado en la carpeta del proyecto)
```bash
# 1. Levantar el servidor
docker compose up -d --build griddb

# 2. Verificar que el nodo y el cluster estén en línea (esperar ~20 s tras el paso 1)
docker exec griddb_server /bin/bash -c "gs_stat -u admin/admin"

# 3. (Solo si se modificaron los CSV) regenerar los INSERT
python tools/generar_inserts.py

# 4. Ejecutar los scripts en orden
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 01_crear_modelo.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 02_insertar_datos.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 03_consultas.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 04_modificaciones.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 05_pruebas_limites.sql

# 5. Shell interactivo (opcional)
docker exec -it -u gsadm griddb_server bash /scripts/ejecutar.sh 03_consultas.sql
docker exec -it -u gsadm griddb_server gs_sh

# 6. Limpiar todo (borra contenedor, red y datos)
docker compose down -v
```
Para rehacer el ejemplo sin bajar el servidor, volver a correr 01 y 02 (el 01 hace `drop table if exists`). El 04 modifica y borra datos, por eso conviene resetear antes de repetirlo.

## Ejecución desde Windows
Usar PowerShell o Git Bash desde la carpeta del proyecto. Los `.sh` deben tener fin de línea LF (el `.gitattributes` lo fuerza).

## Cliente JDBC (opcional)
`docker compose run --rm jdbc-client`

## Decisiones de modelado (resumen)
- `persona`, `socio`, `estado_socio`, `pertenece` se **desnormalizan** en `socio`: `estado_actual` guarda solo el último estado y `disciplinas` lista las disciplinas separadas por `|`. Se pierde el historial de estados.
- `detalle_asistencia`, `planilla_asistencia` y `clase` se reducen a `asistencia`, con clave `(fecha_hora, tipo_dni, nro_dni)`.
- Se usa una **colección con clave compuesta** y no una serie temporal, porque en una serie temporal la clave es solo el `TIMESTAMP` y dos socios en la misma clase chocarían (se prueba en `05_pruebas_limites.sql`).
- Sin claves foráneas, `CHECK`, dominios ni triggers: se prueban a propósito en `05_pruebas_limites.sql`.
