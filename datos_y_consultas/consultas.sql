USE Administracion_Fincas;

-- =====================================================================
-- 1. RN-008: Cálculo del atributo derivado /cuotaOrdinaria por inmueble
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    i.id AS IdInmueble,
    ei.nombre AS TipoInmueble,
    CONCAT_WS('-', i.bloque, i.planta, i.`Número`) AS Ubicacion,
    i.`coeficientedeParticipación` AS Coeficiente,
    ROUND(
        CASE
            WHEN c.pagoCoeficiente = TRUE THEN
                c.baseOrdinariaPeriodo * (i.`coeficientedeParticipación` / 100)
            ELSE
                c.baseOrdinariaPeriodo / (
                    SELECT COUNT(*) FROM Inmueble i2 WHERE i2.Comunidad = c.id
                )
        END, 2
    ) AS cuotaOrdinaria
FROM Inmueble i
JOIN Comunidad c ON i.Comunidad = c.id
JOIN `Enum inmueble` ei ON i.Tipo = ei.id
ORDER BY c.id, i.id;

-- =====================================================================
-- 2. RN-014: Cálculo del atributo derivado /fondosTotales por comunidad
--    (SaldoInicial + Ingresos de vecinos - Facturas pagadas, sin presupuestos)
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
      JOIN Inmueble i ON iv.Inmueble = i.id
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
SELECT
    c.Nombre AS Comunidad,
    i.referenciacatastral,
    CONCAT_WS('-', i.bloque, i.planta, i.`Número`) AS Ubicacion,
    GROUP_CONCAT(DISTINCT p.nombre SEPARATOR ' / ') AS Propietarios,
    SUM(cd.cantidad) AS DeudaTotalEUR
FROM `Cantidad debida` cd
JOIN Inmueble i ON cd.inmueble = i.id
JOIN Comunidad c ON i.Comunidad = c.id
JOIN `I-P` ip ON ip.Inmueble = i.id
JOIN Propietario p ON ip.Propietario = p.id
GROUP BY c.Nombre, i.id, i.referenciacatastral, i.bloque, i.planta, i.`Número`
HAVING SUM(cd.cantidad) > 1000.00;

-- =====================================================================
-- 4. RN-006: Verificación de que los coeficientes suman 100% por comunidad
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    COUNT(i.id) AS TotalInmuebles,
    SUM(i.`coeficientedeParticipación`) AS SumaCoeficientes
FROM Comunidad c
JOIN Inmueble i ON i.Comunidad = c.id
GROUP BY c.id, c.Nombre;

-- =====================================================================
-- 5. RN-010: Detalle de asistencia a juntas (directa y delegada)
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    a.fechaReunion,
    CONCAT_WS('-', i.bloque, i.planta, i.`Número`) AS Inmueble,
    titular.nombre AS Titular,
    CASE WHEN asis.esRepresentado THEN 'Delegada' ELSE 'Directa' END AS Modalidad,
    COALESCE(rep.nombre, '-') AS Representante
FROM Asistencia asis
JOIN Acta a ON asis.Acta = a.id
JOIN Comunidad c ON a.Comunidad = c.id
JOIN Inmueble i ON asis.Inmueble = i.id
JOIN Propietario titular ON asis.Vecino = titular.id
LEFT JOIN Propietario rep ON asis.Representante = rep.id
ORDER BY a.fechaReunion, Inmueble;

-- =====================================================================
-- 6. Facturas reales pendientes de pago (excluyendo presupuestos)
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    pr.nombre AS Proveedor,
    f.numero AS NumeroFactura,
    f.fecha AS FechaEmision,
    f.concepto,
    f.importe
FROM Factura f
JOIN Comunidad c ON f.Comunidad = c.id
JOIN Proveedor pr ON f.Proveedor = pr.id
WHERE f.esPresupuesto = FALSE
  AND f.fechaPago IS NULL;

-- =====================================================================
-- 7. Incidencias abiertas con inmueble, servicio y proveedor asignado
-- =====================================================================
SELECT
    c.Nombre AS Comunidad,
    inc.id AS IdIncidencia,
    inc.fechaComunicacion,
    inc.descripcion,
    inc.estado,
    CONCAT_WS('-', i.bloque, i.planta, i.`Número`) AS InmuebleAfectado,
    COALESCE(pr.nombre, 'Sin asignar') AS Subcontrata
FROM Incidencias inc
JOIN Comunidad c ON inc.Comunidad = c.id
JOIN Inmueble i ON inc.`Inmueble asociado` = i.id
LEFT JOIN Proveedor pr ON inc.Subcontrata = pr.id
WHERE inc.estado <> 'Resuelta';