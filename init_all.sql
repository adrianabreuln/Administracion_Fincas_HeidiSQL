-- Administración de fincas | Inicialización completa para HeidiSQL / MariaDB
-- Archivo > Cargar archivo SQL > init_all.sql (UTF-8). Ejecuta todo con F9.
-- El primer bloque elimina y vuelve a crear Administracion_Fincas.
-- Usa una instancia de prácticas o guarda antes una copia de los datos que necesites.
-- Las diferencias de ejecución respecto a los módulos originales se detallan en CAMBIOS.txt.
-- El bloque de usuarios necesita permisos de administración. Personaliza las cinco contraseñas en tu copia local.

-- enums/enums.sql

DROP DATABASE IF EXISTS Administracion_Fincas;
CREATE DATABASE Administracion_Fincas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE Administracion_Fincas;

CREATE TABLE EnumServicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE EnumInmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO EnumServicio (nombre) VALUES
('Nosolicitado'),
('Solicitado'),
('Activo'),
('Realizado');

INSERT INTO EnumInmueble (nombre) VALUES
('Piso'),
('Garage'),
('Trastero'),
('Empresa');

-- comunidad/propietario.sql

USE Administracion_Fincas;

CREATE TABLE Propietario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    NIF VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    direccion VARCHAR(255) NULL,
    NTlf1 CHAR(15) NULL,
    NTlf2 CHAR(15) NULL UNIQUE,
    Correo1 VARCHAR(150) NULL,
    Correo2 VARCHAR(150) NULL UNIQUE,
    fechacompra DATE NULL,
    Inmueble INT NULL
);

-- comunidad/comunidad.sql

USE Administracion_Fincas;

CREATE TABLE Comunidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(150) NOT NULL UNIQUE,
    Direccion VARCHAR(255) NOT NULL,
    CIF CHAR(9) NOT NULL UNIQUE,
    CuentaBancaria CHAR(24) NOT NULL,
    pagoCoeficiente BOOLEAN NOT NULL DEFAULT TRUE,
    baseOrdinariaPeriodo DECIMAL(10, 2) NULL,
    periodicidadCuota INT NOT NULL,
    SaldoInicial DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    Presidente INT NOT NULL,
    Actas INT NULL,
    Vicepresidente INT NOT NULL,
    CONSTRAINT fk_comunidad_presidente FOREIGN KEY (Presidente) REFERENCES Propietario(id),
    CONSTRAINT fk_comunidad_vicepresidente FOREIGN KEY (Vicepresidente) REFERENCES Propietario(id)
);

-- comunidad/inmueble.sql

USE Administracion_Fincas;

CREATE TABLE Inmueble (
    id INT AUTO_INCREMENT PRIMARY KEY,
    referenciacatastral VARCHAR(20) NOT NULL UNIQUE,
    bloque VARCHAR(20) NULL,
    planta VARCHAR(20) NULL,
    Numero VARCHAR(20) NULL,
    CoeficienteDeParticipacion DECIMAL(6, 3) NOT NULL,
    Comunidad INT NOT NULL,
    Tipo INT NOT NULL,
    CONSTRAINT fk_inmueble_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_inmueble_tipo FOREIGN KEY (Tipo) REFERENCES EnumInmueble(id)
);

ALTER TABLE Propietario
    ADD CONSTRAINT fk_propietario_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id);

-- comunidad/contabilidad_vecinos.sql

USE Administracion_Fincas;

CREATE TABLE CuotaExtra (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    comunidad INT NOT NULL,
    CONSTRAINT fk_cuota_extra_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT chk_cuota_extra_fechas CHECK (fechaFin >= fechaInicio)
);

CREATE TABLE CantidadDebida (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodo INT NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    inmueble INT NOT NULL,
    CONSTRAINT fk_deuda_inmueble FOREIGN KEY (inmueble) REFERENCES Inmueble(id) ON DELETE CASCADE,
    CONSTRAINT uq_deuda_inmueble_periodo UNIQUE (inmueble, periodo),
    CONSTRAINT chk_deuda_no_negativa CHECK (cantidad >= 0)
);

CREATE TABLE IngresoVecino (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATETIME NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL,
    concepto VARCHAR(255) NOT NULL,
    Propietario INT NOT NULL,
    Inmueble INT NOT NULL,
    CONSTRAINT fk_ingreso_propietario FOREIGN KEY (Propietario) REFERENCES Propietario(id),
    CONSTRAINT fk_ingreso_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id),
    CONSTRAINT chk_ingreso_positivo CHECK (cantidad > 0)
);

-- reuniones/acta.sql

USE Administracion_Fincas;

CREATE TABLE Acta (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaReunion DATETIME NOT NULL,
    Comunidad INT NOT NULL,
    CONSTRAINT fk_acta_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE
);

ALTER TABLE Comunidad
    ADD CONSTRAINT fk_comunidad_actas FOREIGN KEY (Actas) REFERENCES Acta(id);

-- reuniones/asistencia.sql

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
    CONSTRAINT uq_asistencia_acta_vecino UNIQUE (Acta, Vecino)
);

-- reuniones/temas_intervenciones.sql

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

-- CuotaExtra carece de la columna Tema. Se conserva el DDL original de la tabla.
-- ALTER TABLE CuotaExtra
--     ADD CONSTRAINT fk_cuota_extra_tema FOREIGN KEY (Tema) REFERENCES Tema(id);

-- gastos/proveedor.sql

USE Administracion_Fincas;

CREATE TABLE Proveedor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    NIFCIF VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    tlf VARCHAR(15) NULL,
    correo VARCHAR(150) NULL,
    Comunidad INT NULL,
    CONSTRAINT fk_proveedor_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT chk_proveedor_contacto CHECK (tlf IS NOT NULL OR correo IS NOT NULL)
);

-- gastos/contrato_servicio.sql

USE Administracion_Fincas;

CREATE TABLE TipoContrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Contrato (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numeroReferencia VARCHAR(50) NOT NULL UNIQUE,
    periodo INT NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NULL,
    Proveedor INT NOT NULL,
    tipo INT NOT NULL,
    Comunidad INT NOT NULL,
    CONSTRAINT fk_contrato_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_contrato_tipo FOREIGN KEY (tipo) REFERENCES TipoContrato(id),
    CONSTRAINT fk_contrato_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id)
);

CREATE TABLE Servicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(255) NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NULL,
    presupuesto DECIMAL(10, 2) NULL,
    estado INT NOT NULL,
    comunidad INT NOT NULL,
    proveedor INT NOT NULL,
    Contrato INT NULL,
    CONSTRAINT fk_servicio_estado FOREIGN KEY (estado) REFERENCES EnumServicio(id),
    CONSTRAINT fk_servicio_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_servicio_proveedor FOREIGN KEY (proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_servicio_contrato FOREIGN KEY (Contrato) REFERENCES Contrato(id),
    CONSTRAINT chk_servicio_fechas CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio)
);

-- gastos/incidencias_facturas.sql

USE Administracion_Fincas;

CREATE TABLE Incidencias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fechaComunicacion DATETIME NOT NULL,
    descripcion TINYTEXT NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'Abierta',
    fechaResolucion DATETIME NULL,
    solucion TEXT NULL,
    InmuebleAsociado INT NOT NULL,
    Subcontrata INT NULL,
    Comunidad INT NOT NULL,
    Factura INT NULL,
    Servicio INT NULL,
    CONSTRAINT fk_incidencias_inmueble FOREIGN KEY (InmuebleAsociado) REFERENCES Inmueble(id),
    CONSTRAINT fk_incidencias_subcontrata FOREIGN KEY (Subcontrata) REFERENCES Proveedor(id),
    CONSTRAINT fk_incidencias_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_incidencias_servicio FOREIGN KEY (Servicio) REFERENCES Servicio(id)
);

CREATE TABLE Factura (
    id INT AUTO_INCREMENT PRIMARY KEY,
    esPresupuesto BOOLEAN NOT NULL DEFAULT FALSE,
    numero VARCHAR(50) NOT NULL,
    fecha DATE NOT NULL,
    fechaPago DATE NULL,
    concepto VARCHAR(255) NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    Comunidad INT NOT NULL,
    servicio INT NULL,
    Proveedor INT NOT NULL,
    Incidencia INT NULL,
    CONSTRAINT fk_factura_comunidad FOREIGN KEY (Comunidad) REFERENCES Comunidad(id),
    CONSTRAINT fk_factura_servicio FOREIGN KEY (servicio) REFERENCES Servicio(id),
    CONSTRAINT fk_factura_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id),
    CONSTRAINT fk_factura_incidencia FOREIGN KEY (Incidencia) REFERENCES Incidencias(id)
);

ALTER TABLE Incidencias
    ADD CONSTRAINT fk_incidencias_factura FOREIGN KEY (Factura) REFERENCES Factura(id);

-- relaciones_nm/tablas_intermedias.sql

USE Administracion_Fincas;

CREATE TABLE CP (
    comunidad INT NOT NULL,
    Proveedor INT NOT NULL,
    PRIMARY KEY (comunidad, Proveedor),
    CONSTRAINT fk_cp_comunidad FOREIGN KEY (comunidad) REFERENCES Comunidad(id) ON DELETE CASCADE,
    CONSTRAINT fk_cp_proveedor FOREIGN KEY (Proveedor) REFERENCES Proveedor(id) ON DELETE CASCADE
);

CREATE TABLE SC (
    TipoDeEmpresa INT NOT NULL,
    Subcontrata INT NOT NULL,
    PRIMARY KEY (TipoDeEmpresa, Subcontrata),
    CONSTRAINT fk_sc_tipo FOREIGN KEY (TipoDeEmpresa) REFERENCES TipoContrato(id) ON DELETE CASCADE,
    CONSTRAINT fk_sc_subcontrata FOREIGN KEY (Subcontrata) REFERENCES Proveedor(id) ON DELETE CASCADE
);

CREATE TABLE IP (
    Inmueble INT NOT NULL,
    Propietario INT NOT NULL,
    PRIMARY KEY (Inmueble, Propietario),
    CONSTRAINT fk_ip_inmueble FOREIGN KEY (Inmueble) REFERENCES Inmueble(id) ON DELETE CASCADE,
    CONSTRAINT fk_ip_propietario FOREIGN KEY (Propietario) REFERENCES Propietario(id) ON DELETE CASCADE
);

-- constraints_triggers/constraints.sql

USE Administracion_Fincas;

-- 1. COMUNIDAD
ALTER TABLE Comunidad
    ADD CONSTRAINT chk_comunidad_cargos_distintos
        CHECK (Presidente <> Vicepresidente),
    ADD CONSTRAINT chk_comunidad_periodicidad
        CHECK (periodicidadCuota > 0),
    ADD CONSTRAINT chk_comunidad_base_ordinaria
        CHECK (baseOrdinariaPeriodo IS NULL OR baseOrdinariaPeriodo >= 0);

-- 2. INMUEBLE
ALTER TABLE Inmueble
    ADD CONSTRAINT chk_inmueble_coeficiente
        CHECK (CoeficienteDeParticipacion > 0 AND CoeficienteDeParticipacion <= 100),
    ADD CONSTRAINT uq_inmueble_ubicacion
        UNIQUE (Comunidad, Tipo, bloque, planta, Numero);

-- 3. CUOTA EXTRA
ALTER TABLE CuotaExtra
    ADD CONSTRAINT chk_cuota_extra_importe
        CHECK (importe > 0);

-- 4. ASISTENCIA
ALTER TABLE Asistencia
    ADD CONSTRAINT chk_asistencia_representacion
        CHECK (
            (esRepresentado = FALSE AND Representante IS NULL)
            OR
            (esRepresentado = TRUE AND Representante IS NOT NULL AND Representante <> Vecino)
        );

-- 5. CONTRATO, SERVICIO Y FACTURA
ALTER TABLE Contrato
    ADD CONSTRAINT chk_contrato_periodo
        CHECK (periodo > 0),
    ADD CONSTRAINT chk_contrato_fechas
        CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio);

ALTER TABLE Servicio
    ADD CONSTRAINT chk_servicio_presupuesto
        CHECK (presupuesto IS NULL OR presupuesto >= 0);

ALTER TABLE Factura
    ADD CONSTRAINT chk_factura_importe
        CHECK (importe > 0),
    ADD CONSTRAINT chk_factura_presupuesto_no_pagado
        CHECK (esPresupuesto = FALSE OR fechaPago IS NULL);

-- constraints_triggers/triggers.sql

USE Administracion_Fincas;

DELIMITER $$

-- =====================================================================
-- RN-006: Control de coeficientes de participación (no superar 100%)
-- =====================================================================
CREATE TRIGGER trg_inmueble_coeficiente_insert
BEFORE INSERT ON Inmueble
FOR EACH ROW
BEGIN
    DECLARE v_suma DECIMAL(10, 3);
    SELECT COALESCE(SUM(CoeficienteDeParticipacion), 0.000)
      INTO v_suma
      FROM Inmueble
     WHERE Comunidad = NEW.Comunidad;

    IF (v_suma + NEW.CoeficienteDeParticipacion) > 100.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: La suma de coeficientes de la comunidad supera el 100%.';
    END IF;
END$$

CREATE TRIGGER trg_inmueble_coeficiente_update
BEFORE UPDATE ON Inmueble
FOR EACH ROW
BEGIN
    DECLARE v_suma DECIMAL(10, 3);
    SELECT COALESCE(SUM(CoeficienteDeParticipacion), 0.000)
      INTO v_suma
      FROM Inmueble
     WHERE Comunidad = NEW.Comunidad AND id <> OLD.id;

    IF (v_suma + NEW.CoeficienteDeParticipacion) > 100.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: La suma de coeficientes de la comunidad supera el 100%.';
    END IF;
END$$

CREATE PROCEDURE sp_validar_coeficientes_comunidad(IN p_comunidad_id INT)
BEGIN
    DECLARE v_suma DECIMAL(10, 3);
    SELECT COALESCE(SUM(CoeficienteDeParticipacion), 0.000)
      INTO v_suma
      FROM Inmueble
     WHERE Comunidad = p_comunidad_id;

    IF v_suma <> 100.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: La suma total de coeficientes de la comunidad debe ser exactamente 100%.';
    END IF;
END$$

-- =====================================================================
-- RN-009: Saldar las deudas más antiguas del propietario al ingresar
-- =====================================================================
CREATE TRIGGER trg_ingreso_vecino_saldar_deuda
AFTER INSERT ON IngresoVecino
FOR EACH ROW
BEGIN
    DECLARE v_restante DECIMAL(10, 2) DEFAULT NEW.cantidad;
    DECLARE v_deuda_id INT;
    DECLARE v_deuda_cant DECIMAL(10, 2);
    DECLARE v_fin INT DEFAULT FALSE;

    DECLARE cur_deudas CURSOR FOR
        SELECT cd.id, cd.cantidad
          FROM CantidadDebida cd
          JOIN IP ip ON cd.inmueble = ip.Inmueble
         WHERE ip.Propietario = NEW.Propietario
           AND cd.cantidad > 0
         ORDER BY cd.periodo ASC, cd.inmueble ASC
         FOR UPDATE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    OPEN cur_deudas;

    bucle_deudas: LOOP
        FETCH cur_deudas INTO v_deuda_id, v_deuda_cant;
        IF v_fin OR v_restante <= 0 THEN
            LEAVE bucle_deudas;
        END IF;

        IF v_restante >= v_deuda_cant THEN
            UPDATE CantidadDebida
               SET cantidad = 0.00
             WHERE id = v_deuda_id;
            SET v_restante = v_restante - v_deuda_cant;
        ELSE
            UPDATE CantidadDebida
               SET cantidad = cantidad - v_restante
             WHERE id = v_deuda_id;
            SET v_restante = 0.00;
        END IF;
    END LOOP;

    CLOSE cur_deudas;
END$$

-- Exigir suma exacta al 100% antes de emitir cargos en CantidadDebida
CREATE TRIGGER trg_cantidad_debida_insert
BEFORE INSERT ON CantidadDebida
FOR EACH ROW
BEGIN
    DECLARE v_comunidad_id INT;
    DECLARE v_suma_coef DECIMAL(10, 3);

    SELECT Comunidad INTO v_comunidad_id
      FROM Inmueble
     WHERE id = NEW.inmueble;

    SELECT COALESCE(SUM(CoeficienteDeParticipacion), 0.000)
      INTO v_suma_coef
      FROM Inmueble
     WHERE Comunidad = v_comunidad_id;

    IF v_suma_coef <> 100.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: No se pueden emitir cargos si los coeficientes de la comunidad no suman 100%.';
    END IF;
END$$

-- =====================================================================
-- RN-010: Validar titularidad del vecino en la comunidad del Acta (INSERT/UPDATE)
-- =====================================================================
CREATE PROCEDURE sp_validar_asistencia(
    IN p_acta_id INT,
    IN p_vecino_id INT,
    IN p_representante_id INT
)
BEGIN
    DECLARE v_com_acta INT;
    DECLARE v_es_titular INT;
    DECLARE v_rep_existe INT;

    SELECT Comunidad INTO v_com_acta FROM Acta WHERE id = p_acta_id;

    SELECT COUNT(*)
      INTO v_es_titular
      FROM IP ip
      JOIN Inmueble i ON ip.Inmueble = i.id
     WHERE ip.Propietario = p_vecino_id
       AND i.Comunidad = v_com_acta;

    IF v_es_titular = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-010: El vecino no es titular de ningún inmueble en la comunidad del acta.';
    END IF;

    IF p_representante_id IS NOT NULL THEN
        SELECT COUNT(*)
          INTO v_rep_existe
          FROM Propietario
         WHERE id = p_representante_id;

        IF v_rep_existe = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-010: El representante indicado no existe.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_asistencia_validacion_insert
BEFORE INSERT ON Asistencia
FOR EACH ROW
BEGIN
    CALL sp_validar_asistencia(NEW.Acta, NEW.Vecino, NEW.Representante);
END$$

CREATE TRIGGER trg_asistencia_validacion_update
BEFORE UPDATE ON Asistencia
FOR EACH ROW
BEGIN
    CALL sp_validar_asistencia(NEW.Acta, NEW.Vecino, NEW.Representante);
END$$

-- =====================================================================
-- RN-011 y RN-006: Validar CuotaExtra (INSERT y UPDATE)
-- =====================================================================
CREATE PROCEDURE sp_validar_cuota_extra(IN p_comunidad_id INT)
BEGIN
    DECLARE v_temas_aceptados INT;
    DECLARE v_suma_coef DECIMAL(10, 3);

    SELECT COUNT(*)
      INTO v_temas_aceptados
      FROM Tema t
      JOIN Acta a ON t.Acta = a.id
     WHERE a.Comunidad = p_comunidad_id
       AND t.aceptado = TRUE;

    IF v_temas_aceptados = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-011: La comunidad no tiene ningún tema aprobado en acta para emitir cuotas extra.';
    END IF;

    SELECT COALESCE(SUM(CoeficienteDeParticipacion), 0.000)
      INTO v_suma_coef
      FROM Inmueble
     WHERE Comunidad = p_comunidad_id;

    IF v_suma_coef <> 100.000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: Los coeficientes de la comunidad deben sumar exactamente 100%.';
    END IF;
END$$

CREATE TRIGGER trg_cuota_extra_aprobacion_insert
BEFORE INSERT ON CuotaExtra
FOR EACH ROW
BEGIN
    CALL sp_validar_cuota_extra(NEW.comunidad);
END$$

CREATE TRIGGER trg_cuota_extra_aprobacion_update
BEFORE UPDATE ON CuotaExtra
FOR EACH ROW
BEGIN
    CALL sp_validar_cuota_extra(NEW.comunidad);
END$$

-- =====================================================================
-- RN-002: Coherencia de Incidencias con Inmueble y Factura (INSERT/UPDATE)
-- =====================================================================
CREATE PROCEDURE sp_validar_incidencia(
    IN p_inmueble_id INT,
    IN p_factura_id INT,
    IN p_comunidad_id INT
)
BEGIN
    DECLARE v_com_inmueble INT;
    DECLARE v_com_factura INT;

    SELECT Comunidad INTO v_com_inmueble
      FROM Inmueble
     WHERE id = p_inmueble_id;

    IF v_com_inmueble <> p_comunidad_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-002: El inmueble asociado no pertenece a la comunidad de la incidencia.';
    END IF;

    IF p_factura_id IS NOT NULL THEN
        SELECT Comunidad INTO v_com_factura
          FROM Factura
         WHERE id = p_factura_id;

        IF v_com_factura <> p_comunidad_id THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-002: La factura asociada no pertenece a la comunidad de la incidencia.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_incidencias_coherencia_insert
BEFORE INSERT ON Incidencias
FOR EACH ROW
BEGIN
    CALL sp_validar_incidencia(NEW.InmuebleAsociado, NEW.Factura, NEW.Comunidad);
END$$

CREATE TRIGGER trg_incidencias_coherencia_update
BEFORE UPDATE ON Incidencias
FOR EACH ROW
BEGIN
    CALL sp_validar_incidencia(NEW.InmuebleAsociado, NEW.Factura, NEW.Comunidad);
END$$

-- =====================================================================
-- RN-013: Coherencia de Factura con Servicio (INSERT y UPDATE)
-- =====================================================================
CREATE PROCEDURE sp_validar_factura(
    IN p_servicio_id INT,
    IN p_comunidad_id INT
)
BEGIN
    DECLARE v_com_serv INT;

    IF p_servicio_id IS NOT NULL THEN
        SELECT comunidad INTO v_com_serv
          FROM Servicio
         WHERE id = p_servicio_id;

        IF v_com_serv <> p_comunidad_id THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-013: El servicio facturado no pertenece a la comunidad de la factura.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_factura_coherencia_insert
BEFORE INSERT ON Factura
FOR EACH ROW
BEGIN
    CALL sp_validar_factura(NEW.servicio, NEW.Comunidad);
END$$

CREATE TRIGGER trg_factura_coherencia_update
BEFORE UPDATE ON Factura
FOR EACH ROW
BEGIN
    CALL sp_validar_factura(NEW.servicio, NEW.Comunidad);
END$$

DELIMITER ;

-- datos_y_consultas/poblado_datos.sql

USE Administracion_Fincas;

-- 1. PROPIETARIOS
INSERT INTO Propietario (id, NIF, nombre, direccion, NTlf1, NTlf2, Correo1, Correo2, fechacompra, Inmueble) VALUES
(1, '28456123A', 'Carlos Mendoza Ruiz', 'Av. de la Palmera 14, 1ºA, Sevilla', '611223344', '954112233', 'cmendoza@email.com', NULL, '2018-03-15', NULL),
(2, '30987654B', 'Elena Navarro Gil', 'Av. de la Palmera 14, 1ºB, Sevilla', '622334455', NULL, 'enavarro@email.com', 'elena.trabajo@email.com', '2019-07-20', NULL),
(3, '45123789C', 'Javier Ortega Soto', 'Av. de la Palmera 14, 2ºA, Sevilla', '633445566', NULL, 'jortega@email.com', NULL, '2020-01-10', NULL),
(4, '52654321D', 'Lucía Fernández Vega', 'Av. de la Palmera 14, 2ºA, Sevilla', '644556677', NULL, 'lfernandez@email.com', NULL, '2020-01-10', NULL),
(5, '14789632E', 'Inversiones Sur S.L.', 'Calle Sierpes 48, Sevilla', '954889900', NULL, 'admin@inversionessur.es', NULL, '2017-11-05', NULL),
(6, '75315984F', 'Marta Domínguez León', 'Calle Betis 22, 1º, Sevilla', '655667788', NULL, 'mdominguez@email.com', NULL, '2021-05-12', NULL),
(7, '29852147G', 'Antonio Salas Morales', 'Calle Betis 22, 2º, Sevilla', '666778899', NULL, 'asalas@email.com', NULL, '2022-09-01', NULL);

-- 2. COMUNIDADES
INSERT INTO Comunidad (id, Nombre, Direccion, CIF, CuentaBancaria, pagoCoeficiente, baseOrdinariaPeriodo, periodicidadCuota, SaldoInicial, Presidente, Actas, Vicepresidente) VALUES
(1, 'Residencial Palmera Sur', 'Av. de la Palmera 14, Sevilla', 'H41001122', 'ES9121000418450200051332', TRUE, 2000.00, 1, 15000.00, 1, NULL, 2),
(2, 'Edificio Triana Río', 'Calle Betis 22, Sevilla', 'H41998877', 'ES1200491500051234567892', FALSE, 900.00, 1, 6500.00, 6, NULL, 7);

-- 3. INMUEBLES (Coeficientes suman 100.000% en ambas comunidades)
INSERT INTO Inmueble (id, referenciacatastral, bloque, planta, Numero, CoeficienteDeParticipacion, Comunidad, Tipo) VALUES
(1, '9872023VH5797S0001WX', 'A', '1', 'A', 22.500, 1, 1),
(2, '9872023VH5797S0002ED', 'A', '1', 'B', 22.500, 1, 1),
(3, '9872023VH5797S0003RF', 'A', '2', 'A', 25.000, 1, 1),
(4, '9872023VH5797S0004TG', 'A', '-1', 'P-01', 5.000, 1, 2),
(5, '9872023VH5797S0005YH', 'A', '-1', 'T-01', 2.500, 1, 3),
(6, '9872023VH5797S0006UJ', 'A', 'Bajo', 'Local-1', 22.500, 1, 4),
(7, '1122334TG4311N0001AB', NULL, '1', '1', 50.000, 2, 1),
(8, '1122334TG4311N0002CD', NULL, '2', '2', 50.000, 2, 1);

UPDATE Propietario SET Inmueble = 1 WHERE id = 1;
UPDATE Propietario SET Inmueble = 2 WHERE id = 2;
UPDATE Propietario SET Inmueble = 3 WHERE id IN (3, 4);
UPDATE Propietario SET Inmueble = 6 WHERE id = 5;
UPDATE Propietario SET Inmueble = 7 WHERE id = 6;
UPDATE Propietario SET Inmueble = 8 WHERE id = 7;

INSERT INTO IP (Inmueble, Propietario) VALUES
(1, 1),
(4, 1),
(2, 2),
(5, 2),
(3, 3),
(3, 4),
(6, 5),
(7, 6),
(8, 7);

-- 4. ACTAS, ASISTENCIAS, TEMAS E INTERVENCIONES
INSERT INTO Acta (id, fechaReunion, Comunidad) VALUES
(1, '2026-01-15 19:00:00', 1),
(2, '2026-02-10 18:30:00', 2);

UPDATE Comunidad SET Actas = 1 WHERE id = 1;
UPDATE Comunidad SET Actas = 2 WHERE id = 2;

INSERT INTO Asistencia (id, esRepresentado, Representante, Vecino, Acta, Inmueble) VALUES
(1, FALSE, NULL, 1, 1, 1),
(2, FALSE, NULL, 2, 1, 2),
(3, TRUE, 1, 3, 1, 3),
(4, FALSE, NULL, 5, 1, 6),
(5, FALSE, NULL, 6, 2, 7);

INSERT INTO Tema (id, Tema, descripcion, aceptado, Acta) VALUES
(1, 'Derrama impermeabilización cubierta', 'Aprobación de derrama extraordinaria para reparar filtraciones en la azotea.', TRUE, 1),
(2, 'Instalación de placas solares', 'Estudio de viabilidad para autoconsumo comunitario.', FALSE, 1),
(3, 'Pintura de portal y escalera', 'Renovación de pintura plástica en zonas comunes.', TRUE, 2);

INSERT INTO Intervencion (id, texto, Asistente, Tema) VALUES
(1, 'Se presentan tres presupuestos; el de Impermeabilizaciones Andaluzas ofrece 10 años de garantía.', 1, 1),
(2, 'Estoy de acuerdo en acometer la obra antes de las lluvias de primavera.', 2, 1),
(3, 'Propongo posponer las placas solares hasta amortizar la derrama de la cubierta.', 4, 2);

-- 5. CUOTAS EXTRA, CANTIDADES DEBIDAS E INGRESOS
INSERT INTO CuotaExtra (id, fechaInicio, fechaFin, importe, comunidad) VALUES
(1, '2026-03-01', '2026-05-31', 150.00, 1),
(2, '2026-03-01', '2026-04-30', 80.00, 2);

INSERT INTO CantidadDebida (id, periodo, cantidad, inmueble) VALUES
(1, 202601, 450.00, 1),
(2, 202602, 450.00, 1),
(3, 202601, 500.00, 3),
(4, 202602, 500.00, 3),
(5, 202603, 650.00, 3),
(6, 202601, 450.00, 7);

INSERT INTO IngresoVecino (id, fecha, cantidad, concepto, Propietario, Inmueble) VALUES
(1, '2026-02-15 10:20:00', 600.00, 'Transferencia cuotas enero y parcial febrero', 1, 1),
(2, '2026-02-18 12:00:00', 450.00, 'Pago cuota enero', 6, 7);

-- 6. PROVEEDORES, CONTRATOS Y SERVICIOS
INSERT INTO Proveedor (id, NIFCIF, nombre, tlf, correo, Comunidad) VALUES
(1, 'B41223344', 'Ascensores Giralda S.L.', '954001122', 'mantenimiento@ascensoresgiralda.es', 1),
(2, 'B41556677', 'Limpiezas Guadalquivir S.L.', '954334455', 'info@limpiezasguadalquivir.es', 1),
(3, 'B41889900', 'Impermeabilizaciones Andaluzas S.A.', '954667788', 'obras@impandaluzas.es', 1),
(4, 'B41774411', 'Electricidad Triana S.L.', '954998877', 'averias@electriana.es', 2);

INSERT INTO CP (comunidad, Proveedor) VALUES
(1, 1), (1, 2), (1, 3), (2, 2), (2, 4);

INSERT INTO TipoContrato (id, nombre) VALUES
(1, 'Mantenimiento de ascensores'),
(2, 'Limpieza de zonas comunes'),
(3, 'Obras y rehabilitación'),
(4, 'Instalaciones eléctricas');

INSERT INTO SC (TipoDeEmpresa, Subcontrata) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4);

INSERT INTO Contrato (id, numeroReferencia, periodo, fechaInicio, fechaFin, Proveedor, tipo, Comunidad) VALUES
(1, 'CTR-2026-001', 12, '2026-01-01', '2026-12-31', 1, 1, 1),
(2, 'CTR-2026-002', 12, '2026-01-01', NULL, 2, 2, 1),
(3, 'CTR-2026-003', 12, '2026-01-01', '2026-12-31', 4, 4, 2);

INSERT INTO Servicio (id, nombre, descripcion, fechaInicio, fechaFin, presupuesto, estado, comunidad, proveedor) VALUES
(1, 'Revisión mensual ascensor portal A', 'Mantenimiento preventivo obligatorio', '2026-01-01', '2026-12-31', 1800.00, 3, 1, 1),
(2, 'Limpieza semanal portal y garaje', 'Limpieza de escaleras, cristales y sótano', '2026-01-01', NULL, 4200.00, 3, 1, 2),
(3, 'Impermeabilización terraza cubierta', 'Aplicación de lámina asfáltica y prueba de estanqueidad', '2026-03-05', '2026-03-20', 3600.00, 4, 1, 3),
(4, 'Revisión cuadro eléctrico general', 'Inspección de diferenciales y alumbrado', '2026-02-01', '2026-02-02', 450.00, 4, 2, 4);

-- 7. FACTURAS E INCIDENCIAS
INSERT INTO Factura (id, esPresupuesto, numero, fecha, fechaPago, concepto, importe, Comunidad, servicio, Proveedor) VALUES
(1, FALSE, 'FAC-2026-101', '2026-01-31', '2026-02-05', 'Cuota mantenimiento ascensor enero 2026', 150.00, 1, 1, 1),
(2, FALSE, 'FAC-2026-102', '2026-02-28', '2026-03-04', 'Cuota limpieza febrero 2026', 350.00, 1, 2, 2),
(3, FALSE, 'FAC-2026-508', '2026-03-21', '2026-03-25', 'Obra impermeabilización cubierta', 3600.00, 1, 3, 3),
(4, TRUE,  'PRES-2026-09', '2026-03-26', NULL, 'Presupuesto reparación luminaria descansillo', 120.00, 2, NULL, 4),
(5, FALSE, 'FAC-2026-210', '2026-02-03', NULL, 'Revisión cuadro eléctrico general', 450.00, 2, 4, 4);

INSERT INTO Incidencias (id, fechaComunicacion, descripcion, InmuebleAsociado, Subcontrata, Comunidad, Factura) VALUES
(1, '2026-02-20 09:15:00', 'Goteras en techo del 2ºA procedentes de cubierta', 3, 3, 1, 3),
(2, '2026-03-25 18:40:00', 'Fallo en luz automática del descansillo 1ª planta', 7, 4, 2, 4);

-- usuarios_y_permisos.sql

-- El archivo independiente conserva el texto recibido. Correspondencias en CAMBIOS.txt.
-- Para usar las cuentas, define sus cinco contraseñas en una copia local antes de la primera carga.
CREATE ROLE IF NOT EXISTS rol_administradora;
CREATE ROLE IF NOT EXISTS rol_contable;
CREATE ROLE IF NOT EXISTS rol_ingeniero;
CREATE ROLE IF NOT EXISTS rol_administrativo;

-- Consulta de los objetos del modelo con correspondencia directa.
GRANT SELECT ON `Administracion\_Fincas`.* TO rol_administradora;

GRANT SELECT ON Administracion_Fincas.Comunidad TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Inmueble TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Propietario TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.IP TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Proveedor TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Contrato TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Servicio TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Incidencias TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Factura TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Acta TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON Administracion_Fincas.Asistencia TO rol_contable, rol_ingeniero, rol_administrativo;

-- Administradora de fincas.
GRANT INSERT, UPDATE ON Administracion_Fincas.Comunidad TO rol_administradora;
GRANT INSERT, UPDATE ON Administracion_Fincas.Inmueble TO rol_administradora;
GRANT INSERT, UPDATE ON Administracion_Fincas.Propietario TO rol_administradora;
GRANT INSERT, UPDATE ON Administracion_Fincas.IP TO rol_administradora;
GRANT INSERT, UPDATE ON Administracion_Fincas.Proveedor TO rol_administradora;

-- Ingeniero de organización.
GRANT INSERT, UPDATE ON Administracion_Fincas.Servicio TO rol_ingeniero;
GRANT INSERT, UPDATE (estado, fechaResolucion, solucion)
    ON Administracion_Fincas.Incidencias TO rol_ingeniero;

-- Administrativo. Los datos de contacto pertenecen a la fila del propietario.
GRANT UPDATE (NIF, nombre, direccion, NTlf1, NTlf2, Correo1, Correo2)
    ON Administracion_Fincas.Propietario TO rol_administrativo;

-- cuota, anotacion_contable y gasto_administracion carecen de equivalencia inequívoca.
-- Los permisos concretos que dependen de esos objetos figuran en CAMBIOS.txt.

-- 4. Una cuenta individual por empleado.
CREATE USER IF NOT EXISTS 'fincas_administradora'@'localhost' IDENTIFIED BY '<CLAVE_1>';
CREATE USER IF NOT EXISTS 'fincas_contable'@'localhost' IDENTIFIED BY '<CLAVE_2>';
CREATE USER IF NOT EXISTS 'fincas_ingeniero'@'localhost' IDENTIFIED BY '<CLAVE_3>';
CREATE USER IF NOT EXISTS 'fincas_administrativo_1'@'localhost' IDENTIFIED BY '<CLAVE_4>';
CREATE USER IF NOT EXISTS 'fincas_administrativo_2'@'localhost' IDENTIFIED BY '<CLAVE_5>';

-- 5. Asignar un rol y activarlo por defecto al iniciar sesión.
GRANT rol_administradora TO 'fincas_administradora'@'localhost';
GRANT rol_contable TO 'fincas_contable'@'localhost';
GRANT rol_ingeniero TO 'fincas_ingeniero'@'localhost';
GRANT rol_administrativo TO 'fincas_administrativo_1'@'localhost',
                           'fincas_administrativo_2'@'localhost';

SET DEFAULT ROLE rol_administradora FOR 'fincas_administradora'@'localhost';
SET DEFAULT ROLE rol_contable FOR 'fincas_contable'@'localhost';
SET DEFAULT ROLE rol_ingeniero FOR 'fincas_ingeniero'@'localhost';
SET DEFAULT ROLE rol_administrativo FOR 'fincas_administrativo_1'@'localhost';
SET DEFAULT ROLE rol_administrativo FOR 'fincas_administrativo_2'@'localhost';

-- datos_y_consultas/consultas.sql

USE Administracion_Fincas;

-- =====================================================================
-- 1. RN-008: Cálculo del atributo derivado /cuotaOrdinaria por inmueble
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    i.id AS IdInmueble,
    ei.nombre AS TipoInmueble,
    CONCAT_WS('-', i.bloque, i.planta, i.Numero) AS Ubicacion,
    i.CoeficienteDeParticipacion AS Coeficiente,
    ROUND(
        CASE
            WHEN c.pagoCoeficiente = TRUE THEN
                c.baseOrdinariaPeriodo * (i.CoeficienteDeParticipacion / 100)
            ELSE
                c.baseOrdinariaPeriodo / (
                    SELECT COUNT(*) FROM Inmueble i2 WHERE i2.Comunidad = c.id
                )
        END, 2
    ) AS cuotaOrdinaria
FROM Inmueble i
JOIN Comunidad c ON i.Comunidad = c.id
JOIN EnumInmueble ei ON i.Tipo = ei.id
ORDER BY c.id, i.id;

-- =====================================================================
-- 2. RN-014: Cálculo del atributo derivado /fondosTotales por comunidad
-- =====================================================================
SELECT
    c.id,
    c.Nombre AS Comunidad,
    c.SaldoInicial,
    COALESCE(ing.total_ingresos, 0.00) AS TotalIngresosVecinos,
    COALESCE(fac.total_pagado, 0.00) AS TotalFacturasPagadas,
    (c.SaldoInicial + COALESCE(ing.total_ingresos, 0.00) - COALESCE(fac.total_pagado, 0.00)) AS fondosTotales
FROM Comunidad c
LEFT JOIN (
    SELECT i.Comunidad, SUM(iv.cantidad) AS total_ingresos
      FROM IngresoVecino iv
      JOIN Propietario p ON iv.Propietario = p.id
      JOIN Inmueble i ON p.Inmueble = i.id
     GROUP BY i.Comunidad
) ing ON ing.Comunidad = c.id
LEFT JOIN (
    SELECT Comunidad, SUM(importe) AS total_pagado
      FROM Factura
     WHERE fechaPago IS NOT NULL
       AND esPresupuesto = FALSE
     GROUP BY Comunidad
) fac ON fac.Comunidad = c.id;

-- =====================================================================
-- 3. RN-007: Alerta automática contable (deuda acumulada > 1000 EUR)
-- =====================================================================
WITH DeudaPorInmueble AS (
    SELECT
        inmueble,
        SUM(cantidad) AS DeudaTotalEUR
    FROM CantidadDebida
    GROUP BY inmueble
    HAVING SUM(cantidad) > 1000.00
)
SELECT
    c.Nombre AS Comunidad,
    i.referenciacatastral,
    CONCAT_WS('-', i.bloque, i.planta, i.Numero) AS Ubicacion,
    GROUP_CONCAT(DISTINCT p.nombre ORDER BY p.nombre SEPARATOR ' / ') AS Propietarios,
    d.DeudaTotalEUR
FROM DeudaPorInmueble d
JOIN Inmueble i ON d.inmueble = i.id
JOIN Comunidad c ON i.Comunidad = c.id
JOIN IP ip ON ip.Inmueble = i.id
JOIN Propietario p ON ip.Propietario = p.id
GROUP BY c.Nombre, i.id, i.referenciacatastral, i.bloque, i.planta, i.Numero, d.DeudaTotalEUR;

-- =====================================================================
-- 4. RN-006: Verificación de que los coeficientes suman 100% por comunidad
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    COUNT(i.id) AS TotalInmuebles,
    SUM(i.CoeficienteDeParticipacion) AS SumaCoeficientes
FROM Comunidad c
JOIN Inmueble i ON i.Comunidad = c.id
GROUP BY c.id, c.Nombre;

-- =====================================================================
-- 5. RN-010: Detalle de asistencia a juntas (directa y delegada)
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    a.fechaReunion,
    titular.nombre AS Titular,
    CASE WHEN asis.esRepresentado THEN 'Delegada' ELSE 'Directa' END AS Modalidad,
    COALESCE(rep.nombre, '-') AS Representante
FROM Asistencia asis
JOIN Acta a ON asis.Acta = a.id
JOIN Comunidad c ON a.Comunidad = c.id
JOIN Propietario titular ON asis.Vecino = titular.id
LEFT JOIN Propietario rep ON asis.Representante = rep.id
ORDER BY a.fechaReunion, titular.nombre;

-- =====================================================================
-- 6. Facturas reales pendientes de pago (excluyendo presupuestos)
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    COALESCE(pr.nombre, 'Sin servicio asociado') AS Proveedor,
    f.numero AS NumeroFactura,
    f.fecha AS FechaEmision,
    f.concepto,
    f.importe
FROM Factura f
JOIN Comunidad c ON f.Comunidad = c.id
LEFT JOIN Servicio s ON f.servicio = s.id
LEFT JOIN Proveedor pr ON s.proveedor = pr.id
WHERE f.esPresupuesto = FALSE
  AND f.fechaPago IS NULL;

-- =====================================================================
-- 7. Incidencias registradas con inmueble afectado, subcontrata y factura
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    inc.id AS IdIncidencia,
    inc.fechaComunicacion,
    inc.descripcion,
    CONCAT_WS('-', i.bloque, i.planta, i.Numero) AS InmuebleAfectado,
    COALESCE(pr.nombre, 'Sin asignar') AS Subcontrata,
    COALESCE(f.numero, 'Sin factura') AS FacturaAsociada
FROM Incidencias inc
JOIN Comunidad c ON inc.Comunidad = c.id
JOIN Inmueble i ON inc.InmuebleAsociado = i.id
LEFT JOIN Proveedor pr ON inc.Subcontrata = pr.id
LEFT JOIN Factura f ON inc.Factura = f.id;
