CREATE DATABASE IF NOT EXISTS Administracion_Fincas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE Administracion_Fincas;

CREATE TABLE `Enum Servicio` (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE `Enum inmueble` (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO `Enum Servicio` (nombre) VALUES
('Nosolicitado'),
('Solicitado'),
('Activo'),
('Realizado');

INSERT INTO `Enum inmueble` (nombre) VALUES
('Piso'),
('Garage'),
('Trastero'),
('Empresa');