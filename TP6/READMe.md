# TP6 - GridDB - VARIANTE con gs_import (SIN PROBAR)

Los datos se cargan con la herramienta oficial `gs_import`
(CSV + JSON de metadatos).

## Diferencias con la version INSERT
| | Version INSERT | Esta variante |
|---|---|---|
| Crear tablas | `01_crear_modelo.sql` | `gs_import` las crea desde `public.*_properties.json` |
| Cargar datos | `02_insertar_datos.sql`  | `gs_import` lee `public.*.csv` directamente |
| Dockerfile | instala `griddb-ce-cli` | ademas compila `gs_import` desde GitHub (Gradle, Java 8) |
| Archivos de datos | 2 CSV | 2 CSV + 2 JSON |

## Orden de ejecucion
```bash
docker compose down -v
docker compose up -d --build griddb
docker exec griddb_server /bin/bash -c "gs_stat -u admin/admin"
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 01_limpiar.sql
docker exec -u gsadm griddb_server bash /scripts/importar.sh
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 03_consultas.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 04_modificaciones.sql
docker exec -u gsadm griddb_server bash /scripts/ejecutar.sh 05_pruebas_limites.sql
```

## Puntos a verificar (la especificacion no los deja claros)
1. **El build del Dockerfile**: puede fallar el `git clone`, el Gradle wrapper o la version de Java.
2. **Clave compuesta**: se declara con `rowKeySet`. La especificacion dice que combinarlo con `rowKeyAssigned` da error, por eso no se usa. Confirmar que la clave `(tipo_dni, nro_dni)` quede aplicada (el `05` prueba una PK duplicada).
3. **NULL**: `disciplinas` de Nicolas Ibarra esta como cadena vacia `""`. Puede quedar como texto vacio y no como NULL. Verificar con `select nombre from socio where disciplinas is null;` (si no devuelve nada, es cadena vacia).
4. **TIMESTAMP**: formato `yyyy-MM-dd'T'HH:mm:ss.SSSZ` (ej. `2026-08-03T20:00:00.000+0000`), tomado de la especificacion.
5. **Compatibilidad de versiones**: expimp fue probado por sus autores con GridDB 5.9 CE; el servidor aca es 5.6.0.
6. **Nombres**: `public.<contenedor>.csv` y `public.<contenedor>_properties.json`, con `"%"`/`"$"` en la cabecera del CSV.
7. **Tipos**: la especificacion lista `BOOLEAN` e `INTEGER` (no `BOOL`/`INT`).
