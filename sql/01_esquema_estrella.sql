CREATE DATABASE IF NOT EXISTS logistica_dw_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE logistica_dw_db;

-- Dimensión de tiempo
CREATE TABLE IF NOT EXISTS dim_tiempo (
    id_tiempo INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL UNIQUE,
    anio INT NOT NULL,
    mes INT NOT NULL,
    nombre_mes VARCHAR(20) NOT NULL,
    trimestre INT NOT NULL
);

-- Dimensión de ubicación
CREATE TABLE IF NOT EXISTS dim_ubicacion (
    id_ubicacion INT AUTO_INCREMENT PRIMARY KEY,
    ciudad_destino VARCHAR(80) NOT NULL,
    region VARCHAR(60) NOT NULL,
    UNIQUE KEY uq_ciudad_region (ciudad_destino, region)
);

-- Dimensión de transportista
CREATE TABLE IF NOT EXISTS dim_transportista (
    id_transportista INT AUTO_INCREMENT PRIMARY KEY,
    nombre_transportista VARCHAR(80) NOT NULL UNIQUE
);

-- Tabla de hechos de entregas
CREATE TABLE IF NOT EXISTS fact_entregas (
    id_envio VARCHAR(20) PRIMARY KEY,
    id_tiempo_despacho INT NOT NULL,
    id_tiempo_prometida INT NOT NULL,
    id_tiempo_entrega INT NOT NULL,
    id_ubicacion INT NOT NULL,
    id_transportista INT NOT NULL,
    categoria_producto VARCHAR(60) NOT NULL,
    peso_kg DECIMAL(6,2) NOT NULL CHECK (peso_kg > 0),
    valor_declarado DECIMAL(12,2) NOT NULL CHECK (valor_declarado >= 0),
    costo_envio DECIMAL(12,2) NOT NULL CHECK (costo_envio >= 0),
    CONSTRAINT fk_fact_tiempo_despacho FOREIGN KEY (id_tiempo_despacho) REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fact_tiempo_prometida FOREIGN KEY (id_tiempo_prometida) REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fact_tiempo_entrega FOREIGN KEY (id_tiempo_entrega) REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fact_ubicacion FOREIGN KEY (id_ubicacion) REFERENCES dim_ubicacion(id_ubicacion),
    CONSTRAINT fk_fact_transportista FOREIGN KEY (id_transportista) REFERENCES dim_transportista(id_transportista)
);