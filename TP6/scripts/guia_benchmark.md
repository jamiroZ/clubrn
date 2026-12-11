# Guía de Ejecución y Análisis del Benchmark (Sección 5.2 - TP6)

Este documento detalla cómo ejecutar el experimento propio de rendimiento sobre **GridDB 5.6.0 CE** (10.000 registros $\times$ 3 corridas) para el dominio del **Club Deportivo Río Negro**, junto con la interpretación de cada valor reportado por la salida del script.

---

## 1. Pasos para ejecutar el benchmark

### Paso 1: Levantar el contenedor de GridDB
Desde la carpeta raíz del proyecto (`TP6/`), iniciar el servicio en segundo plano:

```powershell
docker compose up -d
```

### Paso 2: Verificar que `gs_import` tenga su librería accesible (solo si no se reconstruyó la imagen)
Si el contenedor fue creado antes de actualizar el `Dockerfile`, ejecutar una única vez como `root` para asegurar que el JAR compilado esté en `/opt/expimp/lib/`:

```powershell
docker exec -u root griddb_server bash -c "mkdir -p /opt/expimp/lib && cp /opt/expimp/expimp-ce/build/libs/griddb-expimp-ce-all.jar /opt/expimp/lib/ && chown -R gsadm /opt/expimp/lib"
```

### Paso 3: Correr el experimento como usuario `gsadm`
Ejecutar el script principal del benchmark dentro del contenedor:

```powershell
docker exec -u gsadm griddb_server bash /scripts/07_experimento_benchmark.sh
```

> **Nota sobre persistencia:** Al finalizar la tercera corrida, el script ejecuta `DROP TABLE IF EXISTS bench_sesion_ts;` y `DROP TABLE IF EXISTS bench_sesion_sql;` para dejar la base de datos limpia y no mezclar los 10.000 registros de prueba con los datos operativos del club.

---

## 2. Estructura de los datos generados

Cada registro simula una sesión de entrenamiento con un intervalo de 1 minuto entre filas (`timedelta(minutes=i)`) para garantizar que la clave primaria temporal (`RowKey`) sea estrictamente única y evitar sobrescrituras:

| Columna | Tipo GridDB | Rol / Regla de generación |
| :--- | :--- | :--- |
| `fecha_hora` | `TIMESTAMP` (`RowKey`) | Inicio en `2025-01-01T08:00:00Z`, incrementando +1 minuto por fila. |
| `disciplina` | `STRING` | Alterna entre `"Voley"` y `"Handball"`. |
| `categoria` | `STRING` | Rota entre `"Infantiles"`, `"Juveniles"` y `"Adultos"`. |
| `presentes` | `INTEGER` | Cantidad de asistentes (valores entre `10` y `24`). |
| `ausentes` | `INTEGER` | Cantidad de ausentes (valores entre `0` y `5`). |

---

## 3. Explicación de cada valor en la salida

Al finalizar la ejecución, el script imprime el contexto del entorno, el detalle de cada corrida y una tabla resumen en milisegundos (`ms`):

### A. Encabezado del entorno de prueba
* **`Version GridDB` (`5.6.0-40337 CE`):** Confirma el uso de **Community Edition**, acotada a un único nodo (`MASTER` con 128 particiones) sin escalabilidad horizontal multinodo.
* **`CPU` y `RAM`:** Recursos de cómputo asignados al contenedor Docker en el host donde se ejecuta la prueba.

### B. Métricas medidas por etapa (Media y Mediana)

Dado que cada etapa invoca un proceso cliente independiente (`gs_sh` o `gs_import`), todos los tiempos incluyen el costo base fijo de levantar el intérprete CLI y realizar el *handshake* de red (~350–420 ms):

1. **`1. Conexion (gs_sh handshake)`**
   * **Qué mide:** Tiempo que tarda `gs_sh` en abrirse, resolver las direcciones de los puertos NoSQL (`10001`) y SQL (`20001`), autenticar al usuario `admin` y desconectarse sin ejecutar consultas.
    Actúa como **línea base**. En la Corrida 1 suele ser ligeramente mayor (*cold start* de binarios en memoria), estabilizándose en las corridas 2 y 3. Por ello se reporta tanto la **media** como la **mediana** (que filtra el pico inicial).

2. **`2. Inicializacion (DROP + CREATE)`**
   * **Qué mide:** Tiempo de conexión más el borrado de contenedores previos (`DROP TABLE IF EXISTS`) y la creación de la tabla relacional `bench_sesion_sql ... USING TIMESERIES`.
   Al arrojar valores prácticamente iguales a la conexión pura, demuestra que la creación y eliminación de esquemas en memoria en GridDB es casi instantánea (< 15 ms).

3. **`3a. Carga 10.000 filas (gs_import / NoSQL)`**
   * **Qué mide:** Tiempo total de la herramienta Java `gs_import` para leer el archivo `.csv`, crear el contenedor `bench_sesion_ts` e insertar los 10.000 registros en lotes (`multiPut`) directamente por el puerto **NoSQL (`10001`)**.
   Demuestra el rendimiento nativo de ingesta por lotes de GridDB (~15.000 a 17.600 filas/s incluso incluyendo el arranque de la JVM).

4. **`3b. Carga 10.000 filas (SQL INSERT 1x1)`**
   * **Qué mide:** Tiempo que tarda `gs_sh` en enviar 10.000 sentencias `INSERT INTO bench_sesion_sql VALUES (...);` individuales a través del motor **SQL (`20001`)**.
   Es aproximadamente **8 veces más lento** que la carga en lote NoSQL (`gs_import`), porque cada sentencia SQL individual debe pasar por el parser relacional, planificador y confirmación transaccional fila por fila.

5. **`4a. Consulta rango/AVG (TQL)`**
   * **Qué mide:** Tiempo de conexión más la ejecución de `SELECT AVG(presentes) WHERE fecha_hora >= ... AND fecha_hora < ...` mediante **TQL** directo sobre el contenedor `TimeSeries` (filtrando un rango de 4 días).
   

6. **`4b. Consulta rango/AVG (SQL)`**
   * **Qué mide:** Tiempo de conexión más la ejecución de la consulta equivalente `SELECT count(*), avg(presentes) FROM bench_sesion_sql WHERE fecha_hora >= ... AND fecha_hora < ...` mediante el motor **SQL**.
   