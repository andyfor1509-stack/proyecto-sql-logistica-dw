import pandas as pd
import numpy as np
from pathlib import Path

# Configuración de semilla para reproducibilidad
np.random.seed(42)
n_registros = 500

# Catálogos base
ciudades_region = [
    ("Bogotá", "Andina", 12000),
    ("Medellín", "Andina", 14500),
    ("Cali", "Pacífica", 15000),
    ("Barranquilla", "Caribe", 18000),
    ("Bucaramanga", "Andina", 15500),
    ("Cartagena", "Caribe", 18500),
    ("Pereira", "Eje Cafetero", 13500),
    ("Armenia", "Eje Cafetero", 13500),
]

transportistas = ["Servientrega", "Coordinadora", "Inter Rapidísimo", "Envía"]
categorias = ["Tecnología", "Hogar", "Moda", "Deportes", "Electrodomésticos"]

# Generación de fechas entre enero y junio de 2026
fechas_despacho = pd.to_datetime(
    np.random.choice(pd.date_range("2026-01-01", "2026-06-30"), size=n_registros)
)

# Días prometidos (entre 2 y 5 días) y días reales (algunos con retraso)
dias_prometidos = np.random.randint(2, 6, size=n_registros)
retraso_extra = np.random.choice([-1, 0, 0, 0, 1, 2, 4], size=n_registros)
dias_reales = np.maximum(1, dias_prometidos + retraso_extra)

fechas_prometidas = fechas_despacho + pd.to_timedelta(dias_prometidos, unit="D")
fechas_entrega = fechas_despacho + pd.to_timedelta(dias_reales, unit="D")

# Selección aleatoria de destinos y atributos
idx_destinos = np.random.randint(0, len(ciudades_region), size=n_registros)
destinos = [ciudades_region[i] for i in idx_destinos]

df = pd.DataFrame({
    "id_envio": [f"ENV-{1000 + i}" for i in range(n_registros)],
    "fecha_despacho": fechas_despacho.strftime("%Y-%m-%d"),
    "fecha_prometida": fechas_prometidas.strftime("%Y-%m-%d"),
    "fecha_entrega": fechas_entrega.strftime("%Y-%m-%d"),
    "ciudad_destino": [d[0] for d in destinos],
    "region": [d[1] for d in destinos],
    "costo_base": [d[2] for d in destinos],
    "transportista": np.random.choice(transportistas, size=n_registros),
    "categoria_producto": np.random.choice(categorias, size=n_registros),
    "peso_kg": np.round(np.random.uniform(0.5, 25.0, size=n_registros), 2),
    "valor_declarado": np.random.randint(45000, 2500000, size=n_registros),
})

# Cálculo del costo real de envío según peso y transportista
factor_transp = df["transportista"].map({
    "Servientrega": 1.10,
    "Coordinadora": 1.05,
    "Inter Rapidísimo": 0.95,
    "Envía": 1.00
})
df["costo_envio"] = np.round((df["costo_base"] + df["peso_kg"] * 1200) * factor_transp, 0).astype(int)
df.drop(columns=["costo_base"], inplace=True)

# Guardar CSV limpio listo para carga en MySQL
ruta_salida = Path(__file__).resolve().parent.parent / "data" / "entregas_limpio.csv"
df.to_csv(ruta_salida, index=False, encoding="utf-8")

print(f"Dataset generado con éxito: {len(df)} registros en {ruta_salida}")
