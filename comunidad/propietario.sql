USE Administracion_Fincas;

CREATE TABLE Propietario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    NIF VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(255) NULL,
    `Nº Tlf-1` CHAR(15) NULL,
    `Nº Tlf-2` CHAR(15) NULL UNIQUE,
    `Correo-1` VARCHAR(150) NULL,
    `Correo-2` VARCHAR(150) NULL UNIQUE,
    fechacompra DATE NULL,
    Inmueble INT NULL
);