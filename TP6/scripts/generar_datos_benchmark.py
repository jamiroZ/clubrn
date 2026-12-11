#!/usr/bin/env python3
"""
Genera los archivos de entrada para el Experimento 5.2 (Benchmark de 10.000 registros):
  - bench_sesion_ts_properties.json (esquema NoSQL TimeSeries para gs_import)
  - public.bench_sesion_ts.csv (10.000 filas de datos para la carga masiva NoSQL)
  - inserts_sql.gsh (10.000 sentencias INSERT individuales para el motor SQL)
"""
import json
import os
import sys
from datetime import datetime, timedelta, timezone


def generar(output_dir: str, total_registros: int) -> None:
    os.makedirs(output_dir, exist_ok=True)

    # 1. Metadatos del contenedor TimeSeries para gs_import (esquema administrativo del club)
    schema = {
        "version": "4.0.0",
        "container": "bench_sesion_ts",
        "containerFile": "public.bench_sesion_ts.csv",
        "containerFileType": "csv",
        "containerType": "TIME_SERIES",
        "columnSet": [
            {"columnName": "fecha_hora", "type": "TIMESTAMP", "notNull": True},
            {"columnName": "disciplina", "type": "STRING", "notNull": True},
            {"columnName": "categoria", "type": "STRING", "notNull": True},
            {"columnName": "presentes", "type": "INTEGER", "notNull": True},
            {"columnName": "ausentes", "type": "INTEGER", "notNull": True},
        ],
        "rowKeySet": ["fecha_hora"],
    }
    schema_path = os.path.join(output_dir, "bench_sesion_ts_properties.json")
    with open(schema_path, "w", encoding="utf-8") as f_json:
        json.dump(schema, f_json, indent=2)

    # 2. Preparacion de los archivos de datos (NO inserta en la BD todavia; solo escribe en disco)
    csv_path = os.path.join(output_dir, "public.bench_sesion_ts.csv")
    sql_path = os.path.join(output_dir, "inserts_sql.gsh")

    base_time = datetime(2025, 1, 1, 8, 0, 0, tzinfo=timezone.utc)
    disciplinas = ["Voley", "Handball"]
    categorias = ["Infantiles", "Juveniles", "Adultos"]

    with open(csv_path, "w", encoding="utf-8") as f_csv, open(sql_path, "w", encoding="utf-8") as f_sql:
        # Cabeceras requeridas por gs_import
        f_csv.write('"%","bench_sesion_ts_properties.json"\n')
        f_csv.write('"$","public.bench_sesion_ts"\n')

        # Encabezado de conexion para el script SQL de gs_sh
        f_sql.write("setcluster cl dockerGridDB FIXED_LIST 172.28.0.10:10001\n")
        f_sql.write("setclustersql cl dockerGridDB FIXED_LIST 172.28.0.10:20001\n")
        f_sql.write("setuser admin admin\n")
        f_sql.write("connect $cl\n")

        for i in range(total_registros):
            ts = base_time + timedelta(minutes=i)
            ts_csv = ts.strftime("%Y-%m-%dT%H:%M:%S.000+0000")
            ts_sql = ts.strftime("%Y-%m-%dT%H:%M:%SZ")
            disc = disciplinas[i % 2]
            cat = categorias[i % 3]
            pres = 10 + (i % 15)
            aus = i % 6

            # Fila para la futura insercion masiva NoSQL (via gs_import -> multiPut)
            f_csv.write(f'"{ts_csv}","{disc}","{cat}",{pres},{aus}\n')

            # Sentencia SQL individual para la futura insercion relacional (via gs_sh -> SQL)
            f_sql.write(
                f"insert into bench_sesion_sql values (TIMESTAMP('{ts_sql}'), '{disc}', '{cat}', {pres}, {aus});\n"
            )


if __name__ == "__main__":
    destino = sys.argv[1]
    cantidad = int(sys.argv[2]) if len(sys.argv) > 2 else 10000
    generar(destino, cantidad)
