USE administracion_fincas;

CREATE TABLE tipo_contrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE contrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_referencia VARCHAR(50) NOT NULL UNIQUE,
    periodo INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    comunidad_id INT NOT NULL,
    proveedor_id INT NOT NULL,
    tipo_id INT NOT NULL,
    CONSTRAINT fk_contrato_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id),
    CONSTRAINT fk_contrato_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id),
    CONSTRAINT fk_contrato_tipo FOREIGN KEY (tipo_id) REFERENCES tipo_contrato(id)
);

CREATE TABLE servicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    presupuesto DECIMAL(10, 2) NULL,
    estado_id INT NOT NULL,
    comunidad_id INT NOT NULL,
    proveedor_id INT NOT NULL,
    contrato_id INT NULL,
    CONSTRAINT fk_servicio_estado FOREIGN KEY (estado_id) REFERENCES enum_servicio(id),
    CONSTRAINT fk_servicio_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id),
    CONSTRAINT fk_servicio_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id),
    CONSTRAINT fk_servicio_contrato FOREIGN KEY (contrato_id) REFERENCES contrato(id),
    CONSTRAINT chk_servicio_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);