USE Administracion_Fincas;

CREATE TABLE Inmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    referenciacatastral VARCHAR(20) NOT NULL UNIQUE,
    bloque VARCHAR(20) NULL,
    planta VARCHAR(20) NULL,
    `Número` VARCHAR(20) NULL,
    `coeficientedeParticipación` FLOAT NULL,
    Comunidad INT NOT NULL,
    Tipo INT NOT NULL,
    CONSTRAINT fk_inmueble_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_inmueble_tipo FOREIGN KEY (Tipo) REFERENCES `Enum inmueble`(id)
);

ALTER TABLE Propietario
    ADD CONSTRAINT fk_propietario_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id);