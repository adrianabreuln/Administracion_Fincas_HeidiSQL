USE administracion_fincas;

CREATE TABLE acta (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha_reunion DATETIME NOT NULL,
    comunidad_id INT NOT NULL,
    CONSTRAINT fk_acta_comunidad FOREIGN KEY (comunidad_id) REFERENCES comunidad(id) ON DELETE CASCADE
);