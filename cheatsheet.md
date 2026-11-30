# BigQuery CLI (`bq`) Cheatsheet

## Instalación y autenticación

```bash
# Instalar Google Cloud CLI (incluye bq)
# https://cloud.google.com/sdk/docs/install

gcloud auth login              # Iniciar sesión en tu cuenta de Google
gcloud auth application-default login  # Credenciales para ADC
gcloud config set project MI_PROYECTO  # Establecer proyecto por defecto
gcloud components update       # Actualizar componentes (incluye bq)
bq version                     # Ver versión de bq
```

## Proyectos y datasets

```bash
bq ls                                # Listar datasets del proyecto actual
bq ls --project_id=MI_PROYECTO       # Listar datasets de otro proyecto
bq mk MI_DATASET                     # Crear dataset
bq mk --dataset --location=EU mi_dataset   # Crear dataset con ubicación
bq show MI_DATASET                   # Ver detalle de un dataset
bq rm -r MI_DATASET                  # Borrar dataset (recursivo)
bq rm -d MI_DATASET                  # Borrar solo si está vacío
```

## Tablas

```bash
bq ls MI_DATASET                                        # Listar tablas de un dataset
bq mk MY_DATASET.MY_TABLE                               # Crear tabla vacía
bq show MY_DATASET.MY_TABLE                             # Ver esquema y metadata
bq show --schema MY_DATASET.MY_TABLE                    # Ver solo el esquema (JSON)
bq mk --schema schema.json MY_DATASET.MY_TABLE          # Crear tabla desde esquema
bq rm -t MY_DATASET.MY_TABLE                            # Borrar tabla (pide confirmación)
bq rm -f -t MY_DATASET.MY_TABLE                         # Borrar sin confirmación
bq update MY_DATASET.MY_TABLE schema.json              # Actualizar esquema
bq head -n 20 MY_DATASET.MY_TABLE                       # Ver las primeras filas
bq select 'SELECT * FROM dataset.tabla LIMIT 10'        # Ver resultado de una consulta
```

## Consultas (queries)

```bash
bq query 'SELECT 1'                                          # Consulta simple
bq query --use_legacy_sql=false 'SELECT * FROM ds.tbl'      # SQL estándar (recomendado)
bq query --dry_run 'SELECT * FROM ds.tbl'                   # Validar sin ejecutar (estima bytes)
bq query --nouse_legacy_sql --max_rows=100 'SELECT ...'     # Limitar filas mostradas
bq query --use_legacy_sql=false --format=json 'SELECT ...'  # Salida en JSON
bq query --use_legacy_sql=false --format=csv 'SELECT ...'   # Salida en CSV
bq query --use_legacy_sql=false --destination_table=ds.nueva 'SELECT ...' # Guardar en tabla
bq query --use_legacy_sql=false --dry_run --format=json '...' # Ver bytes estimados
```

## Carga e importación (load)

```bash
bq load MY_DATASET.MY_TABLE ./datos.csv                   # Cargar CSV (detecta esquema)
bq load --autodetect MY_DATASET.MY_TABLE ./datos.csv      # Autodetectar esquema
bq load --source_format=NEWLINE_DELIMITED_JSON ds.tbl ./datos.json
bq load --source_format=PARQUET --autodetect ds.tbl ./datos.parquet
bq load --source_format=CSV --skip_leading_rows=1 --field_delimiter=',' \
       --autodetect ds.tbl ./datos.csv
bq load --replace MY_DATASET.MY_TABLE ./datos.csv         # Reemplazar tabla completa
bq load --append_table MY_DATASET.MY_TABLE ./datos.csv    # Añadir filas
bq load -m --autodetect ds.tbl gs://bucket/datos.csv      # Cargar desde GCS
```

## Exportación (extract)

```bash
bq extract MY_DATASET.MY_TABLE gs://bucket/salida.csv              # Exportar a CSV
bq extract --destination_format=CSV ds.tbl gs://bucket/salida.csv
bq extract --destination_format=NEWLINE_DELIMITED_JSON ds.tbl gs://b/out.json
bq extract --destination_format=PARQUET ds.tbl gs://b/out.parquet
bq extract --compression=GZIP ds.tbl gs://bucket/salida.csv.gz
bq extract --destination_format=AVRO ds.tbl gs://b/out.avro
```

## Copiar y mover datos

```bash
bq cp MY_DATASET.ORIGEN MY_DATASET.DESTINO                 # Copiar tabla
bq cp -a MY_DATASET.ORIGEN MY_DATASET.DESTINO              # Añadir a tabla existente
bq cp -f MY_DATASET.ORIGEN MY_DATASET.DESTINO              # Sobrescribir destino
bq cp -r MY_DATASET.ORIGEN MY_OTRO_DATASET.DESTINO         # Copiar entre datasets
bq mv MY_DATASET.ORIGEN MY_DATASET.DESTINO                 # Mover (renombrar) tabla
```

## Jobs

```bash
bq ls -j                     # Listar jobs recientes
bq ls -j -a                  # Listar todos los jobs (incluidos finalizados)
bq show -j JOB_ID            # Ver detalle de un job
bq cancel JOB_ID             # Cancelar un job
bq wait JOB_ID               # Esperar a que termine un job
```

## Permisos y seguridad

```bash
bq add-iam-policy-binding MI_DATASET \
   --member=user:persona@ejemplo.com --role=roles/bigquery.dataViewer
bq remove-iam-policy-binding MI_DATASET \
   --member=user:persona@ejemplo.com --role=roles/bigquery.dataViewer
bq get-iam-policy MI_DATASET
```

## Proyecto y configuración

```bash
bq show --format=prettyjson MI_DATASET    # Ver metadata en JSON
bq ls --format=json MI_DATASET            # Listar en JSON
bq ls --format=csv MI_DATASET             # Listar en CSV
bq --project_id=MI_PROYECTO ls            # Operar sobre otro proyecto
bq --location=US mk MI_DATASET            # Operar sobre otra ubicación
bq --help                                 # Ayuda general
bq <comando> --help                       # Ayuda de un comando concreto
```

## Formatos de salida comunes

| Flag | Descripción |
|------|-------------|
| `--format=prettyjson` | JSON legible (por defecto en `show`) |
| `--format=json` | JSON compacto |
| `--format=csv` | CSV |
| `--format=pretty` | Tabla legible en terminal |

## Ejemplos rápidos

```bash
# Explorar datasets y tablas
bq ls
bq ls mi_dataset

# Consultar con SQL estándar y guardar resultado
bq query --use_legacy_sql=false \
  --destination_table=mi_dataset.resultado \
  'SELECT COUNT(*) AS total FROM mi_dataset.tabla'

# Analizar costo estimado antes de ejecutar
bq query --dry_run --use_legacy_sql=false \
  'SELECT * FROM mi_dataset.tabla WHERE fecha = "2024-01-01"'

# Cargar CSV con cabecera
bq load --autodetect --source_format=CSV --skip_leading_rows=1 \
  mi_dataset.datos ./datos.csv
```
