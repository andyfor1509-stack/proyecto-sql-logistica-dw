# Análisis de Desempeño Logístico y Data Warehouse en SQL (`proyecto-sql-logistica-dw`)

Proyecto end-to-end de Ingeniería y Análisis de Datos enfocado en operaciones de logística y distribución en Colombia. Implementa un flujo ETL en Python y un **Data Warehouse con arquitectura de Esquema Estrella** en MySQL para evaluar tiempos de entrega, cumplimiento OTIF (*On-Time In-Full*), costos de flete y rendimiento por transportista y región.

## Arquitectura del Proyecto

```text
proyecto-sql-logistica-dw/
├── data/
│   └── entregas_limpio.csv          # Dataset limpio con 500 registros de envíos
├── scripts/
│   ├── 01_generar_y_limpiar.py      # Generación, limpieza y estandarización de datos
│   └── 02_cargar_dw.py              # Pipeline ETL de carga hacia las dimensiones y tabla de hechos
├── sql/
│   ├── 01_esquema_estrella.sql      # DDL del Data Warehouse (dimensiones, hechos e índices)
│   └── 02_consultas_analiticas.sql  # Consultas KPI, CTEs, Window Functions y vista ejecutiva
└── README.md