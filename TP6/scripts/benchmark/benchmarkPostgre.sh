#!/bin/bash
# ==============================================================================
# TP6 - Seccion 5.2: Benchmark en PostgreSQL 16
# Dominio: Club Deportivo Rio Negro (10.000 registros de sesiones de entrenamiento)
# ==============================================================================
set -e

TOTAL_REGISTROS=10000
CORRIDAS=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/datos_benchmark"
mkdir -p "$DATA_DIR"

# --- CONFIGURACION DEL CONTENEDOR POSTGRESQL ---
PG_CONT="nodo1"          # En el servidor de la facu o local (ajustar si es labbd_postgres)
PG_USER="postgres"
PG_DB="clubrn"           # o grupo4_clubrn

ahora_ms() {
  python3 -c 'import time; print(int(time.time() * 1000))'
}

echo "=================================================================="
echo " EXPERIMENTO 5.2 - BENCHMARK POSTGRESQL ($TOTAL_REGISTROS reg x $CORRIDAS corridas)"
echo "=================================================================="
echo "Fecha/Hora: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
echo "Version PG: $(docker exec "$PG_CONT" psql -U "$PG_USER" -tAc "SELECT version();" | cut -d',' -f1)"
echo "CPU: $(nproc) cores | RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "=================================================================="

# 1. Generar los archivos de datos de forma persistente (si no existen o para refrescarlos)
python3 "$SCRIPT_DIR/generar_datos_benchmark.py" "$DATA_DIR" "$TOTAL_REGISTROS"

RES_PG="$DATA_DIR/resultados_pg.csv"
echo "corrida,t_conexion_ms,t_init_ms,t_carga_lote_ms,t_carga_1x1_ms,t_consulta_ms" > "$RES_PG"

# 2. Ejecutar 3 corridas independientes
for c in $(seq 1 $CORRIDAS); do
  echo ""
  echo "--- Corrida $c de $CORRIDAS (PostgreSQL) ---"

  # A. Conexion (handshake CLI + motor)
  t0=$(ahora_ms)
  docker exec "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" -c "SELECT 1;" > /dev/null
  t1=$(ahora_ms)
  t_conn=$((t1 - t0))

  # B. Inicializacion: limpieza y creacion de tabla
  t0=$(ahora_ms)
  docker exec -i "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" > /dev/null << 'EOF'
DROP TABLE IF EXISTS bench_sesion_sql;
CREATE TABLE bench_sesion_sql (
  fecha_hora TIMESTAMP PRIMARY KEY,
  disciplina VARCHAR(30) NOT NULL,
  categoria  VARCHAR(30) NOT NULL,
  presentes  INTEGER NOT NULL,
  ausentes   INTEGER NOT NULL
);
EOF
  t1=$(ahora_ms)
  t_init=$((t1 - t0))

  # C1. Carga masiva en lote (\copy desde CSV en una sola transaccion)
  t0=$(ahora_ms)
  docker exec -i "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" \
    -c "\copy bench_sesion_sql FROM STDIN WITH (FORMAT csv)" < "$DATA_DIR/datos_relacional.csv" > /dev/null
  t1=$(ahora_ms)
  t_lote=$((t1 - t0))

  # Vaciar tabla antes de medir insercion 1x1
  docker exec "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" -c "TRUNCATE TABLE bench_sesion_sql;" > /dev/null

  # C2. Carga SQL fila por fila (10.000 sentencias INSERT individuales)
  t0=$(ahora_ms)
  docker exec -i "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" < "$DATA_DIR/inserts_pg.sql" > /dev/null
  t1=$(ahora_ms)
  t_1x1=$((t1 - t0))

  # Actualizar estadisticas para el optimizador
  docker exec "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" -c "ANALYZE bench_sesion_sql;" > /dev/null

  # D. Consulta analitica (AVG(presentes) sobre rango de 4 dias = 5.280 filas)
  t0=$(ahora_ms)
  docker exec "$PG_CONT" psql -U "$PG_USER" -d "$PG_DB" \
    -c "SELECT COUNT(*), AVG(presentes) FROM bench_sesion_sql WHERE fecha_hora >= '2025-01-01 08:00:00' AND fecha_hora < '2025-01-05 00:00:00';" > /dev/null
  t1=$(ahora_ms)
  t_query=$((t1 - t0))

  echo "Conexion: ${t_conn} ms | Init: ${t_init} ms | COPY (10k): ${t_lote} ms | SQL INSERT (10k): ${t_1x1} ms | AVG Query: ${t_query} ms"
  echo "$c,$t_conn,$t_init,$t_lote,$t_1x1,$t_query" >> "$RES_PG"
done

# 3. Resumen estadistico
echo ""
echo "=================================================================="
echo " RESUMEN ESTADISTICO POSTGRESQL ($CORRIDAS CORRIDAS - MILISEGUNDOS)"
echo "=================================================================="
python3 - "$RES_PG" << 'PYEOF'
import sys, csv, statistics

with open(sys.argv[1], newline="") as f:
    rows = list(csv.DictReader(f))

metricas = [
    ("t_conexion_ms",   "1. Conexion (psql handshake)"),
    ("t_init_ms",       "2. Inicializacion (DROP + CREATE)"),
    ("t_carga_lote_ms", "3a. Carga 10.000 filas (COPY CSV)"),
    ("t_carga_1x1_ms",  "3b. Carga 10.000 filas (SQL INSERT 1x1)"),
    ("t_consulta_ms",   "4. Consulta rango/AVG (SQL)")
]

print(f"{'Etapa / Operacion':<44} | {'Media (ms)':>10} | {'Mediana (ms)':>12}")
print("-" * 72)
for key, label in metricas:
    vals = [float(r[key]) for r in rows]
    print(f"{label:<44} | {statistics.mean(vals):>10.1f} | {statistics.median(vals):>12.1f}")
PYEOF

echo ""
echo "Tabla 'bench_sesion_sql' persistida con $TOTAL_REGISTROS filas en PostgreSQL."
echo "Resultados guardados en: $RES_PG"