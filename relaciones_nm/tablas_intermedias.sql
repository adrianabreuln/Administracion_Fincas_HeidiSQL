USE Administracion_Fincas;

CREATE TABLE `C-P` (
    comunidad INT NOT NULL,
    Proveedor INT NOT NULL,
    PRIMARY KEY (comunidad, Proveedor),
    CONSTRAINT fk_cp_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_cp_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id) ON DELETE CASCADE
);

CREATE TABLE `S-C` (
    `Tipo de empresa` INT NOT NULL,
    Subcontrata INT NOT NULL,
    PRIMARY KEY (`Tipo de empresa`, Subcontrata),
    CONSTRAINT fk_sc_tipo FOREIGN KEY (`Tipo de empresa`) REFERENCES TipoContrato(id) ON DELETE CASCADE,
    CONSTRAINT fk_sc_subcontrata FOREIGN KEY (Subcontrata) REFERENCES Proveedor(id) ON DELETE CASCADE
);

CREATE TABLE `I-P` (
    Inmueble INT NOT NULL,
    Propietario INT NOT NULL,
    PRIMARY KEY (Inmueble, Propietario),
    CONSTRAINT fk_ip_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id) ON DELETE CASCADE,
    CONSTRAINT fk_ip_propietario FOREIGN KEY (Propietario) REFERENCES Propietario(id) ON DELETE CASCADE
);