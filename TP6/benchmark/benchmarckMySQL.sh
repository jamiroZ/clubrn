#!/bin/bash
# ==============================================================================
# TP6 - Seccion 5.2: Benchmark en MySQL 8.4
# Dominio: Club Deportivo Rio Negro (10.000 registros de sesiones de entrenamiento)
# ==============================================================================
set -e

TOTAL_REGISTROS=10000
CORRIDAS=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/datos_benchmark"
mkdir -p "$DATA_DIR"

# --- CONFIGURACION DEL CONTENEDOR MYSQL ---
MY_CONT="nodo-mysql"     # En el servidor de la facu o local (ajustar si es labbd_mysql)
MY_USER="root"
MY_PASS="mysql"
MY_DB="clubrn"           # o grupo4_clubrn

ahora_ms() {
  python3 -c 'import time; print(int(time.time() * 1000))'
}

echo "=================================================================="
echo " EXPERIMENTO 5.2 - BENCHMARK MYSQL ($TOTAL_REGISTROS reg x $CORRIDAS corridas)"
echo "=================================================================="
echo "Fecha/Hora: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
echo "Version MySQL: $(docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" -Nse "SELECT VERSION();" 2>/dev/null)"
echo "CPU: $(nproc) cores | RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo "=================================================================="

# 1. Generar los archivos de datos de forma persistente
python3 "$SCRIPT_DIR/generar_datos_benchmark.py" "$DATA_DIR" "$TOTAL_REGISTROS"

# Copiar CSV al contenedor para LOAD DATA LOCAL INFILE
docker cp "$DATA_DIR/datos_relacional.csv" "$MY_CONT:/tmp/datos_relacional.csv"
docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" -e "SET GLOBAL local_infile = 1;" 2>/dev/null || true

RES_MY="$DATA_DIR/resultados_my.csv"
echo "corrida,t_conexion_ms,t_init_ms,t_carga_lote_ms,t_carga_1x1_ms,t_consulta_ms" > "$RES_MY"

# 2. Ejecutar 3 corridas independientes
for c in $(seq 1 $CORRIDAS); do
  echo ""
  echo "--- Corrida $c de $CORRIDAS (MySQL) ---"

  # A. Conexion (handshake CLI + motor)
  t0=$(ahora_ms)
  docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" -e "SELECT 1;" > /dev/null 2>&1
  t1=$(ahora_ms)
  t_conn=$((t1 - t0))

  # B. Inicializacion: limpieza y creacion de tabla
  t0=$(ahora_ms)
  docker exec -i "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" > /dev/null 2>&1 << 'EOF'
DROP TABLE IF EXISTS bench_sesion_sql;
CREATE TABLE bench_sesion_sql (
  fecha_hora DATETIME PRIMARY KEY,
  disciplina VARCHAR(30) NOT NULL,
  categoria  VARCHAR(30) NOT NULL,
  presentes  INT NOT NULL,
  ausentes   INT NOT NULL
) ENGINE=InnoDB;
EOF
  t1=$(ahora_ms)
  t_init=$((t1 - t0))

  # C1. Carga masiva en lote (LOAD DATA LOCAL INFILE desde CSV)
  t0=$(ahora_ms)
  docker exec "$MY_CONT" mysql --local-infile=1 -u"$MY_USER" -p"$MY_PASS" "$MY_DB" \
    -e "LOAD DATA LOCAL INFILE '/tmp/datos_relacional.csv' INTO TABLE bench_sesion_sql FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n';" > /dev/null 2>&1
  t1=$(ahora_ms)
  t_lote=$((t1 - t0))

  # Vaciar tabla antes de medir insercion 1x1
  docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" -e "TRUNCATE TABLE bench_sesion_sql;" > /dev/null 2>&1

  # C2. Carga SQL fila por fila (10.000 sentencias INSERT individuales)
  t0=$(ahora_ms)
  docker exec -i "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" < "$DATA_DIR/inserts_mysql.sql" > /dev/null 2>&1
  t1=$(ahora_ms)
  t_1x1=$((t1 - t0))

  # Actualizar estadisticas para el optimizador
  docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" -e "ANALYZE TABLE bench_sesion_sql;" > /dev/null 2>&1

  # D. Consulta analitica (AVG(presentes) sobre rango de 4 dias = 5.280 filas)
  t0=$(ahora_ms)
  docker exec "$MY_CONT" mysql -u"$MY_USER" -p"$MY_PASS" "$MY_DB" \
    -e "SELECT COUNT(*), AVG(presentes) FROM bench_sesion_sql WHERE fecha_hora >= '2025-01-01 08:00:00' AND fecha_hora < '2025-01-05 00:00:00';" > /dev/null 2>&1
  t1=$(ahora_ms)
  t_query=$((t1 - t0))

  echo "Conexion: ${t_conn} ms | Init: ${t_init} ms | LOAD DATA (10k): ${t_lote} ms | SQL INSERT (10k): ${t_1x1} ms | AVG Query: ${t_query} ms"
  echo "$c,$t_conn,$t_init,$t_lote,$t_1x1,$t_query" >> "$RES_MY"
done

# Limpiar solo el CSV temporal en /tmp del contenedor
docker exec "$MY_CONT" rm -f /tmp/datos_relacional.csv

# 3. Resumen estadistico
echo ""
echo "=================================================================="
echo " RESUMEN ESTADISTICO MYSQL ($CORRIDAS CORRIDAS - MILISEGUNDOS)"
echo "=================================================================="
python3 - "$RES_MY" << 'PYEOF'
import sys, csv, statistics

with open(sys.argv[1], newline="") as f:
    rows = list(csv.DictReader(f))

metricas = [
    ("t_conexion_ms",   "1. Conexion (mysql handshake)"),
    ("t_init_ms",       "2. Inicializacion (DROP + CREATE)"),
    ("t_carga_lote_ms", "3a. Carga 10.000 filas (LOAD DATA CSV)"),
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
echo "Tabla 'bench_sesion_sql' persistida con $TOTAL_REGISTROS filas en MySQL."
echo "Resultados guardados en: $RES_MY"