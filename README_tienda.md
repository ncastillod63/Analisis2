# 🛍️ Proyecto de Análisis de Ventas — Tienda

Este proyecto corresponde a un ejercicio de análisis de datos con **PostgreSQL**, **Python (pandas, SQLAlchemy, matplotlib)** y **Jupyter Notebook**.  
El objetivo es construir una base de datos relacional para una tienda, poblarla con datos simulados y realizar consultas SQL y visualizaciones que permitan analizar el comportamiento de las ventas, clientes y productos.

---

## 📘 Estructura del proyecto

```
📦 tienda/
 ┣ 📄 clientes.csv
 ┣ 📄 productos.csv
 ┣ 📄 ventas.csv
 ┣ 📄 poblar_tienda.ipynb
 ┗ 📄 README.md
```

---

## ⚙️ Requerimientos

Antes de comenzar, asegúrate de tener instalado:

- Python 3.10 o superior  
- PostgreSQL 13 o superior  
- Visual Studio Code o Jupyter Notebook  
- Librerías de Python:
  ```bash
  pip install pandas SQLAlchemy psycopg2-binary matplotlib
  ```

---

## 🧱 1. Creación de la base de datos y esquema

Ejecuta en PostgreSQL (por ejemplo desde **DBeaver**):

```sql
CREATE DATABASE heladeria_db;
\c heladeria_db;
CREATE SCHEMA tienda;
SET search_path TO tienda;
```

### Tablas:

```sql
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ciudad VARCHAR(50),
    edad INT,
    genero VARCHAR(20)
);

CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    precio DECIMAL(10,2)
);

CREATE TABLE ventas (
    id SERIAL PRIMARY KEY,
    cliente_id INT REFERENCES clientes(id),
    producto_id INT REFERENCES productos(id),
    cantidad INT,
    fecha DATE
);
```

---

## 📊 2. Poblamiento de datos con Python

### Archivos CSV generados
- **clientes.csv** — 50 registros  
- **productos.csv** — 100 registros  
- **ventas.csv** — 500 registros  

Los archivos fueron creados con la librería **Faker** para generar datos aleatorios simulando una tienda.

### Cargar los datos en la base
En el notebook `poblar_tienda.ipynb`, se realiza la conexión y carga de los CSV a PostgreSQL:

```python
from sqlalchemy import create_engine
import pandas as pd
from urllib.parse import quote_plus

USER = "postgres"
PASSWORD = "tu_contraseña"
HOST = "localhost"
PORT = 5432
DBNAME = "heladeria_db"
SCHEMA = "tienda"

pwd = quote_plus(PASSWORD)
engine = create_engine(f"postgresql+psycopg2://{USER}:{pwd}@{HOST}:{PORT}/{DBNAME}")

# Leer CSV
df_clientes  = pd.read_csv("clientes.csv")
df_productos = pd.read_csv("productos.csv")
df_ventas    = pd.read_csv("ventas.csv", parse_dates=["fecha"])

# Insertar en PostgreSQL
df_clientes.to_sql("clientes",  engine, schema=SCHEMA, if_exists="append", index=False)
df_productos.to_sql("productos", engine, schema=SCHEMA, if_exists="append", index=False)
df_ventas.to_sql("ventas",      engine, schema=SCHEMA, if_exists="append", index=False)
```

---

## 🧠 3. Consultas SQL principales

1️⃣ **Total de ventas por producto**
```sql
SELECT p.nombre, SUM(v.cantidad) AS unidades, SUM(v.cantidad * p.precio) AS monto
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY p.nombre
ORDER BY monto DESC;
```

2️⃣ **Clientes con mayor monto de compra**
```sql
SELECT c.nombre, SUM(v.cantidad * p.precio) AS total_gastado
FROM tienda.ventas v
JOIN tienda.clientes c ON v.cliente_id = c.id
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY c.nombre
ORDER BY total_gastado DESC;
```

3️⃣ **Promedio de gasto por cliente**
```sql
SELECT c.nombre, ROUND(AVG(v.cantidad * p.precio),2) AS ticket_promedio
FROM tienda.ventas v
JOIN tienda.clientes c ON v.cliente_id = c.id
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY c.nombre
ORDER BY ticket_promedio DESC;
```

4️⃣ **Productos más vendidos por categoría**
```sql
SELECT p.categoria, p.nombre, SUM(v.cantidad) AS unidades
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY p.categoria, p.nombre
ORDER BY p.categoria, unidades DESC;
```

5️⃣ **Ventas por mes del último año**
```sql
SELECT TO_CHAR(DATE_TRUNC('month', v.fecha), 'YYYY-MM') AS mes,
       SUM(v.cantidad) AS unidades,
       SUM(v.cantidad * p.precio) AS monto
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
WHERE v.fecha >= (CURRENT_DATE - INTERVAL '12 months')
GROUP BY mes
ORDER BY mes;
```

---

## 📈 4. Análisis y visualizaciones

En el notebook se incluyen análisis complementarios con **pandas** y **matplotlib**:

- Margen de venta por categoría  
- Diferencias de consumo por género o ciudad  
- Gráficos de ventas mensuales y clientes nuevos  

---

## 🎯 5. KPI’s (Indicadores Clave)

| KPI | Descripción | Fórmula | Interpretación |
|------|--------------|----------|----------------|
| **Ticket promedio** | Gasto promedio por compra | Ingresos totales / Nº ventas | Mide cuánto gasta en promedio un cliente |
| **Retención de clientes** | % de clientes que repiten compra | Clientes t ∩ Clientes t+1 / Clientes t | Evalúa fidelidad |
| **Crecimiento mensual (MoM)** | Variación mes a mes | (Ventas_t - Ventas_t-1)/Ventas_t-1 | Indica crecimiento o caída de ingresos |

---

## 🧾 Resultados esperados

- **Clientes frecuentes** con mayor monto de compra.  
- **Productos estrella** por categoría.  
- Tendencia mensual de ventas.  
- **Segmentación de clientes** por género y ciudad.  
- Identificación de oportunidades de **retención** y **crecimiento**.

---

## 👩‍💻 Autor

**Nadine Castillo Domínguez**  
🎓 Estudiante de Maestría en Gestión y Emprendimiento Tecnológico  
📊 Analista de Datos Junior  

---
