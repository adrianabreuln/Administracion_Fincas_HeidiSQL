USE Administracion_Fincas;

CREATE TABLE Comunidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(150) NOT NULL UNIQUE,
    Direccion VARCHAR(255) NOT NULL,
    CIF CHAR(9) NOT NULL UNIQUE,
    CuentaBancaria CHAR(24) NOT NULL,
    pagoCoeficiente BOOLEAN NOT NULL DEFAULT TRUE,
    baseOrdinariaPeriodo DECIMAL(10, 2) NULL,
    periodicidadCuota INT NOT NULL,
    SaldoInicial DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    Presidente INT NOT NULL,
    Actas INT NULL,
    Vicepresidente INT NOT NULL,
    CONSTRAINT fk_comunidad_presidente FOREIGN KEY (Presidente) REFERENCES Propietario(id),
    CONSTRAINT fk_comunidad_vicepresidente FOREIGN KEY (Vicepresidente) REFERENCES Propietario(id)
);