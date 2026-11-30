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