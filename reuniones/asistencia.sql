USE Administracion_Fincas;

CREATE TABLE Asistencia (
    id INT AUTO_INCREMENT PRIMARY KEY,
    esRepresentado BOOLEAN NOT NULL DEFAULT FALSE,
    Representante INT NULL,
    Vecino INT NOT NULL,
    Acta INT NOT NULL,
    Inmueble INT NOT NULL,
    CONSTRAINT fk_asistencia_representante FOREIGN KEY (Representante) REFERENCES Propietario(id),
    CONSTRAINT fk_asistencia_vecino FOREIGN KEY (Vecino) REFERENCES Propietario(id),
    CONSTRAINT fk_asistencia_acta FOREIGN KEY (Acta) REFERENCES Acta(id) ON DELETE CASCADE,
    CONSTRAINT fk_asistencia_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id),
    CONSTRAINT uq_asistencia_acta_inmueble UNIQUE (Acta, Inmueble)
);