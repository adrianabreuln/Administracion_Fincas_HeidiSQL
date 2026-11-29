USE administracion_fincas;

CREATE TABLE cuota_extra (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    comunidad_id INT NOT NULL,
    tema_id INT NULL,
    CONSTRAINT fk_cuota_extra_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id) ON DELETE CASCADE,
    CONSTRAINT chk_cuota_extra_fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE cantidad_debida (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodo INT NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    inmueble_id INT NOT NULL,
    CONSTRAINT fk_deuda_inmueble FOREIGN KEY (inmueble_id) REFERENCES inmueble(id) ON DELETE CASCADE,
    CONSTRAINT chk_deuda_no_negativa CHECK (cantidad >= 0)
);

CREATE TABLE ingreso_vecino (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATETIME NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL,
    concepto VARCHAR(255) NOT NULL,
    propietario_id INT NOT NULL,
    inmueble_id INT NOT NULL,
    CONSTRAINT fk_ingreso_propietario FOREIGN KEY (propietario_id) REFERENCES propietario(id),
    CONSTRAINT fk_ingreso_inmueble FOREIGN KEY (inmueble_id) REFERENCES inmueble(id),
    CONSTRAINT chk_ingreso_positivo CHECK (cantidad > 0)
);