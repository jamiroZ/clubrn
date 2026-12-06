#!/usr/bin/env python3
"""Genera sql/02_insertar_datos.sql a partir de data/socio.csv y data/asistencia.csv,
para que los INSERT coincidan siempre con los CSV. Uso: python tools/generar_inserts.py"""
import csv
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent

# tipo de cada columna, en el orden del CREATE TABLE
TIPOS = {
    "socio": ["S", "S", "S", "S", "T", "B", "B", "T", "N", "S", "S"],
    "asistencia": ["T", "S", "S", "S", "S", "S"],
}

def literal(valor, tipo):
    if valor == "":
        return "NULL"
    if tipo == "S":
        return "'" + valor.replace("'", "''") + "'"
    if tipo == "T":
        return f"TIMESTAMP('{valor}')"
    if tipo == "B":
        return valor.lower()
    return valor

lineas = ["-- GENERADO por tools/generar_inserts.py desde data/*.csv. No editar a mano."]
for tabla, tipos in TIPOS.items():
    with open(RAIZ / "data" / f"{tabla}.csv", newline="", encoding="utf-8") as f:
        filas = list(csv.reader(f))[1:]
    for fila in filas:
        assert len(fila) == len(tipos), (tabla, fila)
        vals = ", ".join(literal(v, t) for v, t in zip(fila, tipos))
        lineas.append(f"insert into {tabla} values ({vals});")
    lineas.append(f"select count(*) from {tabla};")

(RAIZ / "sql" / "02_insertar_datos.sql").write_text("\n".join(lineas) + "\n", encoding="utf-8")
print("sql/02_insertar_datos.sql generado")
