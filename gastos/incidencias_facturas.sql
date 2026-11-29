USE administracion_fincas;

CREATE TABLE incidencia (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_comunicacion DATETIME NOT NULL,
    descripcion TINYTEXT NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'Abierta',
    fecha_resolucion DATETIME NULL,
    solucion TEXT NULL,
    inmueble_id INT NOT NULL,
    subcontrata_id INT NULL,
    comunidad_id INT NOT NULL,
    servicio_id INT NULL,
    CONSTRAINT fk_incidencia_inmueble FOREIGN KEY (inmueble_id) REFERENCES inmueble(id),
    CONSTRAINT fk_incidencia_subcontrata FOREIGN KEY (subcontrata_id) REFERENCES proveedor(id),
    CONSTRAINT fk_incidencia_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id),
    CONSTRAINT fk_incidencia_servicio FOREIGN KEY (servicio_id) REFERENCES servicio(id)
);

CREATE TABLE factura (
    id INT AUTO_INCREMENT PRIMARY KEY,
    es_presupuesto BOOLEAN NOT NULL DEFAULT FALSE,
    numero VARCHAR(50) NOT NULL,
    fecha DATE NOT NULL,
    fecha_pago DATE NULL,
    concepto VARCHAR(255) NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    comunidad_id INT NOT NULL,
    proveedor_id INT NOT NULL,
    servicio_id INT NULL,
    incidencia_id INT NULL,
    CONSTRAINT fk_factura_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id),
    CONSTRAINT fk_factura_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id),
    CONSTRAINT fk_factura_servicio FOREIGN KEY (servicio_id) REFERENCES servicio(id),
    CONSTRAINT fk_factura_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencia(id)
);