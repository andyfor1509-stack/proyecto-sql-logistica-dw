from pathlib import Path
import pandas as pd
import mysql.connector

# 1. Leer el CSV limpio generado en el paso anterior
ruta_csv = Path(__file__).resolve().parent.parent / "data" / "entregas_limpio.csv"
df = pd.read_csv(ruta_csv)

# 2. Conexión a MySQL (si tu usuario root tiene contraseña, ponla en password="")
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database="logistica_dw_db",
)
cursor = conn.cursor()

meses_es = {
    1: "Enero", 2: "Febrero", 3: "Marzo",
    4: "Abril", 5: "Mayo", 6: "Junio",
    7: "Julio", 8: "Agosto", 9: "Septiembre",
    10: "Octubre", 11: "Noviembre", 12: "Diciembre",
}

# 3. Poblar dim_tiempo con todas las fechas únicas
fechas_unicas = pd.to_datetime(
    pd.concat([df["fecha_despacho"], df["fecha_prometida"], df["fecha_entrega"]]).unique()
)

for f in fechas_unicas:
    cursor.execute(
        """
        INSERT IGNORE INTO dim_tiempo (fecha, anio, mes, nombre_mes, trimestre)
        VALUES (%s, %s, %s, %s, %s)
        """,
        (f.strftime("%Y-%m-%d"), int(f.year), int(f.month), meses_es[int(f.month)], int(f.quarter)),
    )

# 4. Poblar dim_ubicacion
ubicaciones = df[["ciudad_destino", "region"]].drop_duplicates()
for _, row in ubicaciones.iterrows():
    cursor.execute(
        """
        INSERT IGNORE INTO dim_ubicacion (ciudad_destino, region)
        VALUES (%s, %s)
        """,
        (row["ciudad_destino"], row["region"]),
    )

# 5. Poblar dim_transportista
transportistas = df["transportista"].drop_duplicates()
for t in transportistas:
    cursor.execute(
        """
        INSERT IGNORE INTO dim_transportista (nombre_transportista)
        VALUES (%s)
        """,
        (t,),
    )

conn.commit()

# Mapas de llaves para relacionar fact_entregas con las dimensiones
cursor.execute("SELECT id_tiempo, fecha FROM dim_tiempo")
mapa_tiempo = {str(fecha): id_t for id_t, fecha in cursor.fetchall()}

cursor.execute("SELECT id_ubicacion, ciudad_destino, region FROM dim_ubicacion")
mapa_ubicacion = {(ciudad, region): id_u for id_u, ciudad, region in cursor.fetchall()}

cursor.execute("SELECT id_transportista, nombre_transportista FROM dim_transportista")
mapa_transp = {nombre: id_tr for id_tr, nombre in cursor.fetchall()}

# 6. Poblar fact_entregas
for _, row in df.iterrows():
    id_t_desp = mapa_tiempo[row["fecha_despacho"]]
    id_t_prom = mapa_tiempo[row["fecha_prometida"]]
    id_t_ent = mapa_tiempo[row["fecha_entrega"]]
    id_u = mapa_ubicacion[(row["ciudad_destino"], row["region"])]
    id_tr = mapa_transp[row["transportista"]]

    cursor.execute(
        """
        INSERT IGNORE INTO fact_entregas (
            id_envio, id_tiempo_despacho, id_tiempo_prometida, id_tiempo_entrega,
            id_ubicacion, id_transportista, categoria_producto,
            peso_kg, valor_declarado, costo_envio
        )
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """,
        (
            row["id_envio"],
            id_t_desp,
            id_t_prom,
            id_t_ent,
            id_u,
            id_tr,
            row["categoria_producto"],
            float(row["peso_kg"]),
            float(row["valor_declarado"]),
            float(row["costo_envio"]),
        ),
    )

conn.commit()

# 7. Verificar conteos finales
for tabla in ["dim_tiempo", "dim_ubicacion", "dim_transportista", "fact_entregas"]:
    cursor.execute(f"SELECT COUNT(*) FROM {tabla}")
    total = cursor.fetchone()[0]
    print(f"{tabla}: {total} registros")

cursor.close()
conn.close()

