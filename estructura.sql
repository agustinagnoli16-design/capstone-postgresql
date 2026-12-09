-- Ejecutar solo esta sentencia conectado a postgres (fuera de transacciones).
CREATE DATABASE capstone_project;
-- En pgAdmin, abrir Query Tool en capstone_project y ejecutar desde aquí.
BEGIN;
CREATE TABLE clientes (
 id_cliente INTEGER PRIMARY KEY, nombre VARCHAR(100) NOT NULL
);
CREATE TABLE productos (
 id_producto INTEGER PRIMARY KEY, nombre VARCHAR(100) NOT NULL,
 categoria VARCHAR(50) NOT NULL, precio NUMERIC(12,2) CHECK (precio >= 0)
);
CREATE TABLE pedidos (
 id_pedido INTEGER PRIMARY KEY,
 id_cliente INTEGER NOT NULL REFERENCES clientes(id_cliente),
 id_producto INTEGER NOT NULL REFERENCES productos(id_producto),
 fecha DATE, cantidad INTEGER NOT NULL CHECK (cantidad > 0),
 precio_unitario NUMERIC(12,2) CHECK (precio_unitario >= 0)
);
-- Datos sintéticos: cada fila de pedidos representa una compra de un producto.
INSERT INTO clientes VALUES (1,'Ana'),(2,'Bruno'),(3,'Carla'),(4,'Diego'),(5,'Elena'),(6,'Facundo');
INSERT INTO productos VALUES
(1,'Botines','Futbol',100000),(2,'Camiseta','Futbol',50000),
(3,'Pelota','Basket',40000),(4,'Zapatillas','Basket',80000),
(5,'Gorra','Baseball',20000),(6,'Guante','Baseball',NULL);
INSERT INTO pedidos VALUES
(1,1,1,'2026-01-10',2,100000),(2,2,2,'2026-01-12',1,50000),
(3,3,3,'2026-01-15',2,40000),(4,1,4,'2026-02-01',1,80000),
(5,4,5,'2026-02-05',1,20000),(6,2,1,'2026-02-10',1,100000),
(7,5,2,'2026-02-15',2,NULL),(8,1,1,'2026-03-01',1,100000),
(9,3,4,'2026-03-05',2,80000),(10,2,3,'2026-03-10',1,40000),
(11,5,5,NULL,2,20000),(12,4,6,'2026-03-15',1,NULL);
COMMIT;
