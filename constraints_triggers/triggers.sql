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