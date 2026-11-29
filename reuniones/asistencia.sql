USE administracion_fincas;

CREATE TABLE asistencia (
    id INT AUTO_INCREMENT PRIMARY KEY,
    es_representado BOOLEAN NOT NULL DEFAULT FALSE,
    representante_id INT NULL,
    vecino_id INT NOT NULL,
    inmueble_id INT NOT NULL,
    acta_id INT NOT NULL,
    CONSTRAINT fk_asistencia_representante FOREIGN KEY (representante_id) REFERENCES propietario(id),
    CONSTRAINT fk_asistencia_vecino FOREIGN KEY (vecino_id) REFERENCES propietario(id),
    CONSTRAINT fk_asistencia_inmueble FOREIGN KEY (inmueble_id) REFERENCES inmueble(id),
    CONSTRAINT fk_asistencia_acta FOREIGN KEY (acta_id) REFERENCES acta(id) ON DELETE CASCADE,
    CONSTRAINT uq_asistencia_acta_inmueble UNIQUE (acta_id, inmueble_id)
);