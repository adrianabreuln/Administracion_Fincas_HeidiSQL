USE administracion_fincas;

CREATE TABLE proveedor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nif_cif VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    tlf VARCHAR(15) NULL,
    correo VARCHAR(150) NULL,
    CONSTRAINT chk_proveedor_contacto CHECK (tlf IS NOT NULL OR correo IS NOT NULL)
);