DROP DATABASE IF EXISTS Administracion_Fincas;
CREATE DATABASE Administracion_Fincas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE Administracion_Fincas;

CREATE TABLE EnumServicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE EnumInmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO EnumServicio (nombre) VALUES
('Nosolicitado'),
('Solicitado'),
('Activo'),
('Realizado');

INSERT INTO EnumInmueble (nombre) VALUES
('Piso'),
('Garage'),
('Trastero'),
('Empresa');