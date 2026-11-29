USE Administracion_Fincas;

CREATE TABLE Acta (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaReunion DATETIME NOT NULL,
    Comunidad INT NOT NULL,
    CONSTRAINT fk_acta_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE
);

ALTER TABLE Comunidad
    ADD CONSTRAINT fk_comunidad_actas FOREIGN KEY (Actas) REFERENCES Acta(id);