USE Administracion_Fincas;

DELIMITER $$

-- =====================================================================
-- RN-006: Evitar que la suma de coeficientes de una comunidad supere el 100%
-- =====================================================================
CREATE TRIGGER trg_inmueble_coeficiente_insert
BEFORE INSERT ON Inmueble
FOR EACH ROW
BEGIN
    DECLARE v_suma DECIMAL(10, 4);
    SELECT COALESCE(SUM(`coeficientedeParticipación`), 0)
      INTO v_suma
      FROM Inmueble
     WHERE Comunidad = NEW.Comunidad;

    IF (v_suma + COALESCE(NEW.`coeficientedeParticipación`, 0)) > 100.001 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: La suma de coeficientes de la comunidad supera el 100%.';
    END IF;
END$$

CREATE TRIGGER trg_inmueble_coeficiente_update
BEFORE UPDATE ON Inmueble
FOR EACH ROW
BEGIN
    DECLARE v_suma DECIMAL(10, 4);
    SELECT COALESCE(SUM(`coeficientedeParticipación`), 0)
      INTO v_suma
      FROM Inmueble
     WHERE Comunidad = NEW.Comunidad AND id <> OLD.id;

    IF (v_suma + COALESCE(NEW.`coeficientedeParticipación`, 0)) > 100.001 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-006: La suma de coeficientes de la comunidad supera el 100%.';
    END IF;
END$$

-- =====================================================================
-- RN-009: Aplicar cada ingreso de vecino primero a la deuda más antigua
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
        SELECT id, cantidad
          FROM `Cantidad debida`
         WHERE inmueble = NEW.Inmueble AND cantidad > 0
         ORDER BY periodo ASC
         FOR UPDATE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    OPEN cur_deudas;

    bucle_deudas: LOOP
        FETCH cur_deudas INTO v_deuda_id, v_deuda_cant;
        IF v_fin OR v_restante <= 0 THEN
            LEAVE bucle_deudas;
        END IF;

        IF v_restante >= v_deuda_cant THEN
            UPDATE `Cantidad debida`
               SET cantidad = 0.00
             WHERE id = v_deuda_id;
            SET v_restante = v_restante - v_deuda_cant;
        ELSE
            UPDATE `Cantidad debida`
               SET cantidad = cantidad - v_restante
             WHERE id = v_deuda_id;
            SET v_restante = 0.00;
        END IF;
    END LOOP;

    CLOSE cur_deudas;
END$$

-- =====================================================================
-- RN-010: Coherencia de comunidad entre Acta e Inmueble en Asistencia
-- =====================================================================
CREATE TRIGGER trg_asistencia_coherencia_comunidad
BEFORE INSERT ON Asistencia
FOR EACH ROW
BEGIN
    DECLARE v_com_acta INT;
    DECLARE v_com_inmueble INT;

    SELECT Comunidad INTO v_com_acta FROM Acta WHERE id = NEW.Acta;
    SELECT Comunidad INTO v_com_inmueble FROM Inmueble WHERE id = NEW.Inmueble;

    IF v_com_acta <> v_com_inmueble THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-010: El inmueble representado no pertenece a la comunidad del acta.';
    END IF;
END$$

-- =====================================================================
-- RN-011: Cuota extra solo desde un Tema aceptado y de la misma comunidad
-- =====================================================================
CREATE TRIGGER trg_cuota_extra_aprobacion
BEFORE INSERT ON `Cuota extra`
FOR EACH ROW
BEGIN
    DECLARE v_aceptado BOOLEAN;
    DECLARE v_com_acta INT;

    IF NEW.Tema IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-011: Toda cuota extra debe originarse en un Tema de junta.';
    END IF;

    SELECT t.aceptado, a.Comunidad
      INTO v_aceptado, v_com_acta
      FROM Tema t
      JOIN Acta a ON t.Acta = a.id
     WHERE t.id = NEW.Tema;

    IF v_aceptado = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-011: No se puede crear una cuota extra de un tema no aceptado.';
    END IF;

    IF v_com_acta <> NEW.comunidad THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-011: La cuota extra no coincide con la comunidad del acta.';
    END IF;
END$$

-- =====================================================================
-- RN-012: Coherencia de comunidad y proveedor entre Servicio y Contrato
-- =====================================================================
CREATE TRIGGER trg_servicio_coherencia_contrato
BEFORE INSERT ON Servicio
FOR EACH ROW
BEGIN
    DECLARE v_com_contrato INT;
    DECLARE v_prov_contrato INT;

    IF NEW.Contrato IS NOT NULL THEN
        SELECT Comunidad, Proveedor
          INTO v_com_contrato, v_prov_contrato
          FROM Contrato
         WHERE id = NEW.Contrato;

        IF v_com_contrato <> NEW.comunidad OR v_prov_contrato <> NEW.proveedor THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-012: El servicio debe tener la misma comunidad y proveedor que su contrato.';
        END IF;
    END IF;
END$$

-- =====================================================================
-- RN-002: Coherencia de comunidad en Incidencias (Inmueble y Servicio)
-- =====================================================================
CREATE TRIGGER trg_incidencias_coherencia
BEFORE INSERT ON Incidencias
FOR EACH ROW
BEGIN
    DECLARE v_com_inmueble INT;
    DECLARE v_com_servicio INT;

    SELECT Comunidad INTO v_com_inmueble
      FROM Inmueble
     WHERE id = NEW.`Inmueble asociado`;

    IF v_com_inmueble <> NEW.Comunidad THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-002: El inmueble asociado no pertenece a la comunidad de la incidencia.';
    END IF;

    IF NEW.Servicio IS NOT NULL THEN
        SELECT comunidad INTO v_com_servicio
          FROM Servicio
         WHERE id = NEW.Servicio;

        IF v_com_servicio <> NEW.Comunidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-002: El servicio relacionado no pertenece a la comunidad de la incidencia.';
        END IF;
    END IF;
END$$

-- =====================================================================
-- RN-013: Coherencia de Factura con Servicio e Incidencia
-- =====================================================================
CREATE TRIGGER trg_factura_coherencia
BEFORE INSERT ON Factura
FOR EACH ROW
BEGIN
    DECLARE v_com_serv INT;
    DECLARE v_prov_serv INT;
    DECLARE v_com_inc INT;

    IF NEW.servicio IS NOT NULL THEN
        SELECT comunidad, proveedor
          INTO v_com_serv, v_prov_serv
          FROM Servicio
         WHERE id = NEW.servicio;

        IF v_com_serv <> NEW.Comunidad OR v_prov_serv <> NEW.Proveedor THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-013: La factura debe coincidir en comunidad y proveedor con el servicio.';
        END IF;
    END IF;

    IF NEW.Incidencia IS NOT NULL THEN
        SELECT Comunidad INTO v_com_inc
          FROM Incidencias
         WHERE id = NEW.Incidencia;

        IF v_com_inc <> NEW.Comunidad THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Error RN-013: La factura y la incidencia deben pertenecer a la misma comunidad.';
        END IF;
    END IF;
END$$

DELIMITER ;