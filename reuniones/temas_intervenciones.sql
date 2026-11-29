USE administracion_fincas;

CREATE TABLE tema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    tema VARCHAR(200) NOT NULL,
    descripcion TEXT NOT NULL,
    aceptado BOOLEAN NOT NULL DEFAULT FALSE,
    acta_id INT NOT NULL,
    CONSTRAINT fk_tema_acta FOREIGN KEY (acta_id) REFERENCES acta(id) ON DELETE CASCADE
);

CREATE TABLE intervencion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    texto TEXT NOT NULL,
    asistente_id INT NOT NULL,
    tema_id INT NOT NULL,
    CONSTRAINT fk_intervencion_asistente FOREIGN KEY (asistente_id) REFERENCES asistencia(id) ON DELETE CASCADE,
    CONSTRAINT fk_intervencion_tema FOREIGN KEY (tema_id) REFERENCES tema(id) ON DELETE CASCADE
);

-- Vinculación diferida de cuota_extra con el tema aprobado en junta (RN-011)
ALTER TABLE cuota_extra
    ADD CONSTRAINT fk_cuota_extra_tema FOREIGN KEY (tema_id) REFERENCES tema(id);