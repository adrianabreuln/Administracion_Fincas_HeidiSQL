USE Administracion_Fincas;

CREATE TABLE Incidencias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaComunicacion DATETIME NOT NULL,
    descripcion TINYTEXT NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'Abierta',
    fechaResolucion DATETIME NULL,
    solucion TEXT NULL,
    `Inmueble asociado` INT NOT NULL,
    Subcontrata INT NULL,
    Comunidad INT NOT NULL,
    Factura INT NULL,
    Servicio INT NULL,
    CONSTRAINT fk_incidencias_inmueble FOREIGN KEY (`Inmueble asociado`) REFERENCES Inmueble(id),
    CONSTRAINT fk_incidencias_subcontrata FOREIGN KEY (Subcontrata) REFERENCES Proveedor(id),
    CONSTRAINT fk_incidencias_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_incidencias_servicio FOREIGN KEY (Servicio) REFERENCES Servicio(id)
);

CREATE TABLE Factura (
    id INT AUTO_INCREMENT PRIMARY KEY,
    esPresupuesto BOOLEAN NOT NULL DEFAULT FALSE,
    numero VARCHAR(50) NOT NULL,
    fecha DATE NOT NULL,
    fechaPago DATE NULL,
    concepto VARCHAR(255) NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    Comunidad INT NOT NULL,
    servicio INT NULL,
    Proveedor INT NOT NULL,
    Incidencia INT NULL,
    CONSTRAINT fk_factura_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_factura_servicio FOREIGN KEY (servicio) REFERENCES Servicio(id),
    CONSTRAINT fk_factura_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_factura_incidencia FOREIGN KEY (Incidencia) REFERENCES Incidencias(id)
);

ALTER TABLE Incidencias
    ADD CONSTRAINT fk_incidencias_factura FOREIGN KEY (Factura) REFERENCES Factura(id);