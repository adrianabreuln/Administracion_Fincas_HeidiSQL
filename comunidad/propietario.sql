USE Administracion_Fincas;

CREATE TABLE Propietario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    NIF VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(255) NULL,
    NTlf1 CHAR(15) NULL,
    NTlf2 CHAR(15) NULL UNIQUE,
    Correo1 VARCHAR(150) NULL,
    Correo2 VARCHAR(150) NULL UNIQUE,
    fechacompra DATE NULL,
    Inmueble INT NULL
);