USE Administracion_Fincas;

CREATE TABLE Proveedor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    NIFCIF VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    tlf VARCHAR(15) NULL,
    correo VARCHAR(150) NULL,
    Comunidad INT NULL,
    CONSTRAINT fk_proveedor_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT chk_proveedor_contacto CHECK (tlf IS NOT NULL OR correo IS NOT NULL)
);