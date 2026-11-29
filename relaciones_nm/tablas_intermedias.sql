USE administracion_fincas;

-- I-P: Inmueble <-> Propietario
CREATE TABLE inmueble_propietario (
    inmueble_id INT NOT NULL,
    propietario_id INT NOT NULL,
    PRIMARY KEY (inmueble_id, propietario_id),
    CONSTRAINT fk_ip_inmueble FOREIGN KEY (inmueble_id) REFERENCES inmueble(id) ON DELETE CASCADE,
    CONSTRAINT fk_ip_propietario FOREIGN KEY (propietario_id) REFERENCES propietario(id) ON DELETE CASCADE
);

-- C-P: Comunidad <-> Proveedor
CREATE TABLE comunidad_proveedor (
    comunidad_id INT NOT NULL,
    proveedor_id INT NOT NULL,
    PRIMARY KEY (comunidad_id, proveedor_id),
    CONSTRAINT fk_cp_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_cp_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id) ON DELETE CASCADE
);

-- S-C: Tipo de empresa/contrato <-> Subcontrata (Proveedor)
CREATE TABLE proveedor_tipo_contrato (
    tipo_contrato_id INT NOT NULL,
    proveedor_id INT NOT NULL,
    PRIMARY KEY (tipo_contrato_id, proveedor_id),
    CONSTRAINT fk_ptc_tipo FOREIGN KEY (tipo_contrato_id) REFERENCES tipo_contrato(id) ON DELETE CASCADE,
    CONSTRAINT fk_ptc_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id) ON DELETE CASCADE
);