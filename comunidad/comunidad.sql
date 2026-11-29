USE administracion_fincas;

CREATE TABLE comunidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    direccion VARCHAR(255) NOT NULL,
    cif CHAR(9) NOT NULL UNIQUE,
    cuenta_bancaria CHAR(24) NOT NULL,
    pago_coeficiente BOOLEAN NOT NULL DEFAULT TRUE,
    base_ordinaria_periodo DECIMAL(10, 2) NULL,
    periodicidad_cuota INT NOT NULL,
    saldo_inicial DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    presidente_id INT NOT NULL,
    vicepresidente_id INT NOT NULL,
    CONSTRAINT fk_comunidad_presidente FOREIGN KEY (presidente_id) REFERENCES propietario(id),
    CONSTRAINT fk_comunidad_vicepresidente FOREIGN KEY (vicepresidente_id) REFERENCES propietario(id)
);