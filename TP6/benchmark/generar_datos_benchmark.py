#!/usr/bin/env python3
"""
Genera de forma persistente los archivos de entrada para el Experimento 5.2 (10.000 registros):
  - GridDB: bench_sesion_ts_properties.json, public.bench_sesion_ts.csv, inserts_sql.gsh
  - PostgreSQL / MySQL: datos_relacional.csv, inserts_pg.sql, inserts_mysql.sql
"""
import json
import os
import sys
from datetime import datetime, timedelta, timezone


def generar(output_dir: str, total_registros: int) -> None:
    os.makedirs(output_dir, exist_ok=True)

    # 1. Metadatos GridDB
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
    with open(os.path.join(output_dir, "bench_sesion_ts_properties.json"), "w", encoding="utf-8") as f_json:
        json.dump(schema, f_json, indent=2)

    csv_griddb_path = os.path.join(output_dir, "public.bench_sesion_ts.csv")
    sql_griddb_path = os.path.join(output_dir, "inserts_sql.gsh")
    csv_rel_path = os.path.join(output_dir, "datos_relacional.csv")
    sql_pg_path = os.path.join(output_dir, "inserts_pg.sql")
    sql_mysql_path = os.path.join(output_dir, "inserts_mysql.sql")

    base_time = datetime(2025, 1, 1, 8, 0, 0, tzinfo=timezone.utc)
    disciplinas = ["Voley", "Handball"]
    categorias = ["Infantiles", "Juveniles", "Adultos"]

    with (
        open(csv_griddb_path, "w", encoding="utf-8") as f_csv_g,
        open(sql_griddb_path, "w", encoding="utf-8") as f_sql_g,
        open(csv_rel_path, "w", encoding="utf-8") as f_csv_r,
        open(sql_pg_path, "w", encoding="utf-8") as f_sql_pg,
        open(sql_mysql_path, "w", encoding="utf-8") as f_sql_my,
    ):
        # Cabeceras GridDB
        f_csv_g.write('"%","bench_sesion_ts_properties.json"\n')
        f_csv_g.write('"$","public.bench_sesion_ts"\n')
        f_sql_g.write("setcluster cl dockerGridDB FIXED_LIST 172.28.0.10:10001\n")
        f_sql_g.write("setclustersql cl dockerGridDB FIXED_LIST 172.28.0.10:20001\n")
        f_sql_g.write("setuser admin admin\n")
        f_sql_g.write("connect $cl\n")

        for i in range(total_registros):
            ts = base_time + timedelta(minutes=i)
            ts_csv_g = ts.strftime("%Y-%m-%dT%H:%M:%S.000+0000")
            ts_sql_g = ts.strftime("%Y-%m-%dT%H:%M:%SZ")
            ts_rel = ts.strftime("%Y-%m-%d %H:%M:%S")

            disc = disciplinas[i % 2]
            cat = categorias[i % 3]
            pres = 10 + (i % 15)
            aus = i % 6

            # GridDB
            f_csv_g.write(f'"{ts_csv_g}","{disc}","{cat}",{pres},{aus}\n')
            f_sql_g.write(
                f"insert into bench_sesion_sql values (TIMESTAMP('{ts_sql_g}'), '{disc}', '{cat}', {pres}, {aus});\n"
            )

            # CSV Relacional
            f_csv_r.write(f"{ts_rel},{disc},{cat},{pres},{aus}\n")

            # SQL 1x1 PostgreSQL y MySQL
            f_sql_pg.write(
                f"INSERT INTO bench_sesion_sql VALUES ('{ts_rel}', '{disc}', '{cat}', {pres}, {aus});\n"
            )
            f_sql_my.write(
                f"INSERT INTO bench_sesion_sql VALUES ('{ts_rel}', '{disc}', '{cat}', {pres}, {aus});\n"
            )

    print(f"Archivos generados y persistidos en: {os.path.abspath(output_dir)} ({total_registros} registros)")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    destino = sys.argv[1] if len(sys.argv) > 1 else os.path.join(script_dir, "datos_benchmark")
    cantidad = int(sys.argv[2]) if len(sys.argv) > 2 else 10000
    generar(destino, cantidad)