
# 1. Levantar el servidor (descarga la imagen, crea red y volumen)
docker compose -f TP6\docker-compose.yml up -d griddb

# 2. Ver logs del servidor
docker logs griddb_server

# 3. Ver estado del nodo (de la documentación de la imagen)
docker exec griddb_server /bin/bash -c "gs_stat -u admin/admin"

# 4. Correr el cliente JDBC de ejemplo
docker compose -f TP6\docker-compose.yml run --rm jdbc-client

# 5. (Opcional) Verificar versión de imagen para la ficha
docker image inspect griddb/griddb:5.6.0-jammy