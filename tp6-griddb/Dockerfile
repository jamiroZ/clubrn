# GridDB 5.6.0 + CLI (gs_sh), que la imagen oficial no incluye.
# La CLI viene del repo apt de GridDB, version 5.7 (no existe repo 5.6); se verifico con apt-cache que
# griddb-ce-cli no arrastra el paquete del servidor. Necesita Java.
FROM griddb/griddb:5.6.0-jammy
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends wget gnupg ca-certificates \
 && echo 'deb https://www.griddb.net/apt griddb/5.7 multiverse' > /etc/apt/sources.list.d/griddb.list \
 && wget -qO - https://www.griddb.net/apt/griddb.asc | apt-key add - \
 && apt-get update \
 && apt-get install -y --no-install-recommends griddb-ce-cli openjdk-17-jre-headless \
 && rm -rf /var/lib/apt/lists/*
# Volver al usuario original de la imagen base. Verificar con:
#   docker image inspect griddb/griddb:5.6.0-jammy --format "{{.Config.User}}"
# y reemplazar gsadm si devuelve otro valor (o borrar la linea si devuelve vacio).
USER gsadm
