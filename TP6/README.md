# TP6 - GridDB
Los datos se cargan con la herramienta oficial `gs_import`
(CSV + JSON de metadatos), en vez de generar INSERT con Python.

| Crear tablas  `gs_import` las crea desde `public.*_properties.json` |
| Cargar datos  `gs_import` lee `public.*.csv` directamente |
| Dockerfile ademas compila `gs_import` desde GitHub (Gradle, Java 8) |
| Archivos de datos  2 CSV + 2 JSON 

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


