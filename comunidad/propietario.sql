USE administracion_fincas;

CREATE TABLE propietario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nif VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(255) NULL,
    tlf_1 CHAR(15) NULL,
    tlf_2 CHAR(15) NULL UNIQUE,
    correo_1 VARCHAR(150) NULL,
    correo_2 VARCHAR(150) NULL UNIQUE,
    fecha_compra DATE NULL
);