# GridDB 5.6.0 + CLI (gs_sh) + gs_import/gs_export (compilados desde el codigo fuente).
# Probado: build e importacion OK. Riesgos a tener en cuenta: version del repo expimp (probado por sus autores con 5.9 CE),
# acceso a internet durante el build (git, gradle), y Java 8 solo para compilar.
FROM griddb/griddb:5.6.0-jammy
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends wget gnupg ca-certificates git openjdk-8-jdk-headless \
 && echo 'deb https://www.griddb.net/apt griddb/5.7 multiverse' > /etc/apt/sources.list.d/griddb.list \
 && wget -qO - https://www.griddb.net/apt/griddb.asc | apt-key add - \
 && apt-get update \
 && apt-get install -y --no-install-recommends griddb-ce-cli openjdk-17-jre-headless \
 && rm -rf /var/lib/apt/lists/*
# Compilar gs_import / gs_export
RUN git clone --depth 1 https://github.com/griddb/expimp.git /opt/expimp \
 && cd /opt/expimp/expimp-ce \
 && JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64 ./gradlew shadowJar \
 && chmod +x /opt/expimp/bin/gs_import /opt/expimp/bin/gs_export
# Configuracion: conexion por lista fija al mismo nodo (SQL por 20001)
RUN printf '%s\n' \
  'clusterName=dockerGridDB' \
  'mode=FIXED_LIST' \
  'notificationMember=172.28.0.10:10001' \
  'jdbcNotificationMember=172.28.0.10:20001' \
  > /opt/expimp/bin/gs_expimp.properties \
 && chown -R gsadm /opt/expimp
# Volver al usuario original de la imagen base (verificar con: docker image inspect ... --format "{{.Config.User}}")
USER gsadm
