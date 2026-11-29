USE Administracion_Fincas;

CREATE TABLE TipoContrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Contrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numeroReferencia VARCHAR(50) NOT NULL UNIQUE,
    periodo INT NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NULL,
    Proveedor INT NOT NULL,
    tipo INT NOT NULL,
    Comunidad INT NOT NULL,
    CONSTRAINT fk_contrato_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_contrato_tipo FOREIGN KEY (tipo) REFERENCES TipoContrato(id),
    CONSTRAINT fk_contrato_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id)
);

CREATE TABLE Servicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(255) NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NULL,
    presupuesto DECIMAL(10, 2) NULL,
    estado INT NOT NULL,
    comunidad INT NOT NULL,
    proveedor INT NOT NULL,
    Contrato INT NULL,
    CONSTRAINT fk_servicio_estado FOREIGN KEY (estado) REFERENCES `Enum Servicio`(id),
    CONSTRAINT fk_servicio_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_servicio_proveedor FOREIGN KEY (proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_servicio_contrato FOREIGN KEY (Contrato) REFERENCES Contrato(id),
    CONSTRAINT chk_servicio_fechas CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio)
);