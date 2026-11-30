USE Administracion_Fincas;

CREATE TABLE CuotaExtra (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    comunidad INT NOT NULL,
    CONSTRAINT fk_cuota_extra_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT chk_cuota_extra_fechas CHECK (fechaFin >= fechaInicio)
);

CREATE TABLE CantidadDebida (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodo INT NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    inmueble INT NOT NULL,
    CONSTRAINT fk_deuda_inmueble FOREIGN KEY (inmueble) REFERENCES Inmueble(id) ON DELETE CASCADE,
    CONSTRAINT uq_deuda_inmueble_periodo UNIQUE (inmueble, periodo),
    CONSTRAINT chk_deuda_no_negativa CHECK (cantidad >= 0)
);

CREATE TABLE IngresoVecino (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATETIME NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL,
    concepto VARCHAR(255) NOT NULL,
    Propietario INT NOT NULL,
    Inmueble INT NOT NULL,
    CONSTRAINT fk_ingreso_propietario FOREIGN KEY (Propietario) REFERENCES Propietario(id),
    CONSTRAINT fk_ingreso_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id),
    CONSTRAINT chk_ingreso_positivo CHECK (cantidad > 0)
);