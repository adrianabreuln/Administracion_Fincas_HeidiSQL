USE administracion_fincas;

CREATE TABLE inmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    referencia_catastral VARCHAR(20) NOT NULL UNIQUE,
    bloque VARCHAR(20) NULL,
    planta VARCHAR(20) NULL,
    numero VARCHAR(20) NULL,
    coeficiente_participacion DECIMAL(6, 3) NULL,
    comunidad_id INT NOT NULL,
    tipo_id INT NOT NULL,
    CONSTRAINT fk_inmueble_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_inmueble_tipo FOREIGN KEY (tipo_id) REFERENCES enum_inmueble(id)
);