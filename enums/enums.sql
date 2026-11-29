CREATE DATABASE IF NOT EXISTS administracion_fincas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE administracion_fincas;

CREATE TABLE enum_servicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE enum_inmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO enum_servicio (nombre) VALUES
('No solicitado'),
('Solicitado'),
('Activo'),
('Realizado');

INSERT INTO enum_inmueble (nombre) VALUES
('Piso'),
('Garage'),
('Trastero'),
('Empresa');