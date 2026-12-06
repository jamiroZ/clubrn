#!/bin/bash
# Uso (dentro del contenedor): bash /scripts/ejecutar.sh 01_crear_modelo.sql
# Arma un script .gsh = conexion + sentencias del .sql (sin comentarios) y lo corre con gs_sh.
# Despues de cada SELECT agrega "get" para imprimir el resultado.
set -e
archivo="/sql/$1"
[ -f "$archivo" ] || { echo "No existe $archivo"; exit 1; }
dir=$(mktemp -d)
tmp="$dir/run.gsh"
tr -d '\r' < /scripts/conexion.gsh > "$tmp"
tr -d '\r' < "$archivo" | grep -v '^[[:space:]]*--' | grep -v '^[[:space:]]*$' | while IFS= read -r linea; do
  echo "$linea" >> "$tmp"
  case "${linea,,}" in select*) echo "get" >> "$tmp" ;; esac
done
# gs_sh carga un .gsshrc por defecto (cluster myCluster) que falla y demora ~45 s; se elimina
rm -f "$HOME/.gsshrc"
gs_sh "$tmp"
