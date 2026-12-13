#!/bin/bash
# ==============================================================================
# TP6 - GridDB - Seccion 5.2: Experimento propio de rendimiento (Mini Benchmark)
# Dominio: Club Deportivo Rio Negro (10.000 registros de sesiones de entrenamiento)
# Persiste los archivos generados en disco y deja los contenedores poblados.
# ==============================================================================
set -e

TOTAL_REGISTROS=10000
EJECUCIONES=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/datos_benchmark"
mkdir -p "$DATA_DIR"

ahora_ms() {
  python3 -c 'import time; print(int(time.time() * 1000))'
}

# Comandos en gs_sh para la conexion al nodo
ejecutar_gsh() {
  local archivo_gsh="$DATA_DIR/cmd.gsh"
  cat << 'EOF' > "$archivo_gsh"
setcluster cl dockerGridDB FIXED_LIST 172.28.0.10:10001
setclustersql cl dockerGridDB FIXED_LIST 172.28.0.10:20001
setuser admin admin
connect $cl
EOF
  cat >> "$archivo_gsh"
  gs_sh "$archivo_gsh" > /dev/null
}

echo "=================================================================="
echo " EXPERIMENTO 5.2 - BENCHMARK GRIDDB ($TOTAL_REGISTROS registros x $EJECUCIONES ejecuciones)"
echo "=================================================================="
echo "Fecha/Hora: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
echo "Version GridDB: $(gs_stat -u admin/admin 2>/dev/null | grep -m1 'version' || echo '5.6.0 CE')"
echo "Hardware:"
echo "CPU: $(nproc) cores | RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "Directorio de datos persistente: $DATA_DIR"
echo "=================================================================="

# 1. Generar los archivos de entrada de forma persistente (aun NO se inserta nada en GridDB)
python3 "$SCRIPT_DIR/generar_datos_benchmark.py" "$DATA_DIR" "$TOTAL_REGISTROS"

RES_FILE="$DATA_DIR/resultados_griddb.csv"
echo "ejecucion,t_conexion_ms,t_init_ms,t_carga_gsimport_ms,t_carga_sql_ms,t_consulta_tql_ms,t_consulta_sql_ms" > "$RES_FILE"

# 2. Ejecutar 3 ejecuciones independientes desglosando cada etapa
for c in $(seq 1 $EJECUCIONES); do
  echo ""
  echo "--- Ejecucion $c de $EJECUCIONES ---"
  rm -f "$HOME/.gsshrc"

  # A. Conexion y handshake inicial (linea base CLI)
  t0=$(ahora_ms)
  ejecutar_gsh < /dev/null
  t1=$(ahora_ms)
  t_conn=$((t1 - t0))

  # B. Inicializacion: limpieza y creacion de tabla SQL TimeSeries
  t0=$(ahora_ms)
  ejecutar_gsh << 'EOF'
drop table if exists bench_sesion_ts;
drop table if exists bench_sesion_sql;
create table bench_sesion_sql (fecha_hora TIMESTAMP PRIMARY KEY, disciplina STRING, categoria STRING, presentes INTEGER, ausentes INTEGER) using timeseries;
EOF
  t1=$(ahora_ms)
  t_init=$((t1 - t0))

  # ============================================================================
  # C1. INSERCION EN LA CAPA NoSQL / TQL (Contenedor: bench_sesion_ts)
  # (puerto 10001), las inserciones masivas se realizan mediante la API
  # clave-valor (multiPut), invocada aqui por la herramienta oficial gs_import
  # que lee el CSV y carga las 10.000 filas en lote.
  # ============================================================================
  t0=$(ahora_ms)
  (cd /opt/expimp/bin && ./gs_import -u admin/admin --all -d "$DATA_DIR" -f bench_sesion_ts_properties.json) > /dev/null
  t1=$(ahora_ms)
  t_gsimport=$((t1 - t0))

  # ============================================================================
  # C2. INSERCION EN LA CAPA SQL / RELACIONAL (Tabla: bench_sesion_sql)
  # Aqui gs_sh se conecta al motor SQL (puerto 20001) y ejecuta una por una
  # las 10.000 sentencias "INSERT INTO bench_sesion_sql VALUES (...);"
  # generadas en el archivo inserts_sql.gsh.
  # ============================================================================
  t0=$(ahora_ms)
  gs_sh "$DATA_DIR/inserts_sql.gsh" > /dev/null
  t1=$(ahora_ms)
  t_sql_insert=$((t1 - t0))

  # D1. Consulta analitica en TQL (promedio simple de presentes sobre rango de fechas)
  t0=$(ahora_ms)
  ejecutar_gsh << 'EOF'
tql bench_sesion_ts SELECT AVG(presentes) WHERE fecha_hora >= TIMESTAMP('2025-01-01T08:00:00Z') AND fecha_hora < TIMESTAMP('2025-01-05T00:00:00Z')
get
EOF
  t1=$(ahora_ms)
  t_q_tql=$((t1 - t0))

  # D2. Consulta analitica equivalente en SQL (mismo AVG(presentes) sobre el mismo rango)
  t0=$(ahora_ms)
  ejecutar_gsh << 'EOF'
select count(*), avg(presentes) from bench_sesion_sql where fecha_hora >= TIMESTAMP('2025-01-01T08:00:00Z') and fecha_hora < TIMESTAMP('2025-01-05T00:00:00Z');
get
EOF
  t1=$(ahora_ms)
  t_q_sql=$((t1 - t0))

  echo "Conexion: ${t_conn} ms | Init: ${t_init} ms | gs_import (10k): ${t_gsimport} ms | SQL INSERT (10k): ${t_sql_insert} ms | TQL: ${t_q_tql} ms | SQL: ${t_q_sql} ms"
  echo "$c,$t_conn,$t_init,$t_gsimport,$t_sql_insert,$t_q_tql,$t_q_sql" >> "$RES_FILE"
done

# 3. Calcular media y mediana de las ejecuciones
echo ""
echo "=================================================================="
echo " RESUMEN ESTADISTICO ($EJECUCIONES EJECUCIONES - TIEMPOS EN MILISEGUNDOS)"
echo "=================================================================="
python3 - "$RES_FILE" << 'PYEOF'
import sys, csv, statistics

with open(sys.argv[1], newline="") as f:
    rows = list(csv.DictReader(f))

metricas = [
    ("t_conexion_ms", "1. Conexion (gs_sh handshake)"),
    ("t_init_ms", "2. Inicializacion (DROP + CREATE)"),
    ("t_carga_gsimport_ms", "3a. Carga 10.000 filas (gs_import / NoSQL)"),
    ("t_carga_sql_ms", "3b. Carga 10.000 filas (SQL INSERT 1x1)"),
    ("t_consulta_tql_ms", "4a. Consulta rango/AVG (TQL)"),
    ("t_consulta_sql_ms", "4b. Consulta rango/AVG (SQL)")
]

print(f"{'Etapa / Operacion':<44} | {'Media (ms)':>10} | {'Mediana (ms)':>12}")
print("-" * 72)
for key, label in metricas:
    vals = [float(r[key]) for r in rows]
    print(f"{label:<44} | {statistics.mean(vals):>10.1f} | {statistics.median(vals):>12.1f}")
PYEOF

# Limpiar solo el comando auxiliar temporal cmd.gsh
rm -f "$DATA_DIR/cmd.gsh"

echo ""
echo "Archivos y resultados guardados en: $DATA_DIR"
echo "Contenedor 'bench_sesion_ts' y tabla 'bench_sesion_sql' persistidos con $TOTAL_REGISTROS filas en GridDB."