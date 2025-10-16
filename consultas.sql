CREATE SCHEMA tienda;
SET search_path TO tienda;

CREATE DATABASE heladeria_db;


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

--consulta 1
SELECT
  p.id,
  p.nombre AS producto,
  SUM(v.cantidad) AS unidades_vendidas,
  SUM(v.cantidad * p.precio) AS monto_total
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY p.id, p.nombre
ORDER BY monto_total DESC;
--consulta 2

SELECT
  p.id,
  p.nombre AS producto,
  SUM(v.cantidad) AS unidades_vendidas,
  SUM(v.cantidad * p.precio) AS monto_total
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
GROUP BY p.id, p.nombre
ORDER BY monto_total DESC;

--consulta 3
WITH compras AS (
  SELECT
    v.id AS id_venta,
    v.cliente_id,
    (v.cantidad * p.precio) AS monto_venta
  FROM tienda.ventas v
  JOIN tienda.productos p ON v.producto_id = p.id
)
SELECT
  c.id,
  c.nombre AS cliente,
  ROUND(SUM(co.monto_venta)::numeric, 2)       AS total_gastado,
  COUNT(co.id_venta)                            AS numero_compras,
  ROUND(AVG(co.monto_venta)::numeric, 2)        AS ticket_promedio -- promedio por compra
FROM compras co
JOIN tienda.clientes c ON co.cliente_id = c.id
GROUP BY c.id, c.nombre
ORDER BY ticket_promedio DESC;
--consulta 4
WITH ventas_prod AS (
  SELECT
    p.categoria,
    p.id AS producto_id,
    p.nombre AS producto,
    SUM(v.cantidad) AS unidades
  FROM tienda.ventas v
  JOIN tienda.productos p ON v.producto_id = p.id
  GROUP BY p.categoria, p.id, p.nombre
),
ranked AS (
  SELECT
    categoria,
    producto_id,
    producto,
    unidades,
    ROW_NUMBER() OVER (PARTITION BY categoria ORDER BY unidades DESC) AS rn
  FROM ventas_prod
)
SELECT
  categoria,
  producto_id,
  producto,
  unidades
FROM ranked
WHERE rn = 1
ORDER BY categoria;
--consulta 5
SELECT
  to_char(date_trunc('month', v.fecha), 'YYYY-MM') AS mes,
  SUM(v.cantidad)                                  AS unidades,
  SUM(v.cantidad * p.precio)                       AS monto
FROM tienda.ventas v
JOIN tienda.productos p ON v.producto_id = p.id
WHERE v.fecha >= (current_date - INTERVAL '12 months')
GROUP BY date_trunc('month', v.fecha)
ORDER BY mes;
