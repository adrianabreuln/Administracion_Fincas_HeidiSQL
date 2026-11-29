USE Administracion_Fincas;

CREATE TABLE Tema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    Tema VARCHAR(200) NOT NULL,
    descripcion TEXT NOT NULL,
    aceptado BOOLEAN NOT NULL DEFAULT FALSE,
    Acta INT NOT NULL,
    CONSTRAINT fk_tema_acta FOREIGN KEY (Acta) REFERENCES Acta(id) ON DELETE CASCADE
);

CREATE TABLE Intervencion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    texto TEXT NOT NULL,
    Asistente INT NOT NULL,
    Tema INT NOT NULL,
    CONSTRAINT fk_intervencion_asistente FOREIGN KEY (Asistente) REFERENCES Asistencia(id) ON DELETE CASCADE,
    CONSTRAINT fk_intervencion_tema FOREIGN KEY (Tema) REFERENCES Tema(id) ON DELETE CASCADE
);

ALTER TABLE `Cuota extra`
    ADD CONSTRAINT fk_cuota_extra_tema FOREIGN KEY (Tema) REFERENCES Tema(id);