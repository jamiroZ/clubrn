#!/bin/bash
# Uso (dentro del contenedor, como gsadm): bash /scripts/importar.sh
# Crea los contenedores y carga los datos con gs_import, usando los JSON de metadatos + CSV de /data.
set -e
cd /opt/expimp/bin
./gs_import -u admin/admin --all -d /data -f public.socio_properties.json public.asistencia_properties.json
