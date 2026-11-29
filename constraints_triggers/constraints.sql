USE Administracion_Fincas;

-- =====================================================================
-- 1. COMUNIDAD (RN-008: cargos distintos y valores positivos)
-- =====================================================================
ALTER TABLE Comunidad
    ADD CONSTRAINT chk_comunidad_cargos_distintos
        CHECK (Presidente <> Vicepresidente),
    ADD CONSTRAINT chk_comunidad_periodicidad
        CHECK (periodicidadCuota > 0),
    ADD CONSTRAINT chk_comunidad_base_ordinaria
        CHECK (baseOrdinariaPeriodo IS NULL OR baseOrdinariaPeriodo >= 0);

-- =====================================================================
-- 2. INMUEBLE (RN-005: ubicación única por tipo y comunidad; RN-006: coeficientes)
-- =====================================================================
ALTER TABLE Inmueble
    ADD CONSTRAINT chk_inmueble_coeficiente
        CHECK (`coeficientedeParticipación` > 0 AND `coeficientedeParticipación` <= 100),
    ADD CONSTRAINT uq_inmueble_ubicacion
        UNIQUE (Comunidad, Tipo, bloque, planta, `Número`);

-- =====================================================================
-- 3. CONTABILIDAD DE VECINOS (RN-001 y RN-011)
-- =====================================================================
ALTER TABLE `Cuota extra`
    ADD CONSTRAINT chk_cuota_extra_importe
        CHECK (importe > 0);

-- =====================================================================
-- 4. REUNIONES Y ASISTENCIAS (RN-010: asistencia directa vs delegada)
-- =====================================================================
ALTER TABLE Asistencia
    ADD CONSTRAINT chk_asistencia_representacion
        CHECK (
            (esRepresentado = FALSE AND Representante IS NULL)
            OR
            (esRepresentado = TRUE AND Representante IS NOT NULL AND Representante <> Vecino)
        );

-- =====================================================================
-- 5. CONTRATOS, INCIDENCIAS Y FACTURAS (RN-001, RN-003, RN-004, RN-014)
-- =====================================================================
ALTER TABLE Contrato
    ADD CONSTRAINT chk_contrato_periodo
        CHECK (periodo > 0),
    ADD CONSTRAINT chk_contrato_fechas
        CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio);

ALTER TABLE Servicio
    ADD CONSTRAINT chk_servicio_presupuesto
        CHECK (presupuesto IS NULL OR presupuesto >= 0);

ALTER TABLE Incidencias
    ADD CONSTRAINT chk_incidencia_resolucion
        CHECK (
            estado <> 'Resuelta'
            OR (estado = 'Resuelta' AND fechaResolucion IS NOT NULL AND solucion IS NOT NULL)
        );

ALTER TABLE Factura
    ADD CONSTRAINT chk_factura_importe
        CHECK (importe > 0),
    ADD CONSTRAINT chk_factura_presupuesto_no_pagado
        CHECK (esPresupuesto = FALSE OR fechaPago IS NULL);