USE Administracion_Fincas;

-- 1. PROPIETARIOS (Inmueble NULL inicialmente por referencia circular)
INSERT INTO Propietario (id, NIF, nombre, direccion, `Nº Tlf-1`, `Nº Tlf-2`, `Correo-1`, `Correo-2`, fechacompra, Inmueble) VALUES
(1, '28456123A', 'Carlos Mendoza Ruiz', 'Av. de la Palmera 14, 1ºA, Sevilla', '611223344', '954112233', 'cmendoza@email.com', NULL, '2018-03-15', NULL),
(2, '30987654B', 'Elena Navarro Gil', 'Av. de la Palmera 14, 1ºB, Sevilla', '622334455', NULL, 'enavarro@email.com', 'elena.trabajo@email.com', '2019-07-20', NULL),
(3, '45123789C', 'Javier Ortega Soto', 'Av. de la Palmera 14, 2ºA, Sevilla', '633445566', NULL, 'jortega@email.com', NULL, '2020-01-10', NULL),
(4, '52654321D', 'Lucía Fernández Vega', 'Av. de la Palmera 14, 2ºA, Sevilla', '644556677', NULL, 'lfernandez@email.com', NULL, '2020-01-10', NULL),
(5, '14789632E', 'Inversiones Sur S.L.', 'Calle Sierpes 48, Sevilla', '954889900', NULL, 'admin@inversionessur.es', NULL, '2017-11-05', NULL),
(6, '75315984F', 'Marta Domínguez León', 'Calle Betis 22, 1º, Sevilla', '655667788', NULL, 'mdominguez@email.com', NULL, '2021-05-12', NULL),
(7, '29852147G', 'Antonio Salas Morales', 'Calle Betis 22, 2º, Sevilla', '666778899', NULL, 'asalas@email.com', NULL, '2022-09-01', NULL);

-- 2. COMUNIDADES (Comunidad 1: por coeficiente; Comunidad 2: cuota igual)
INSERT INTO Comunidad (id, Nombre, `Dirección`, CIF, `Cuenta bancaria`, pagoCoeficiente, baseOrdinariaPeriodo, periodicidadCuota, SaldoInicial, Presidente, Actas, Vicepresidente) VALUES
(1, 'Residencial Palmera Sur', 'Av. de la Palmera 14, Sevilla', 'H41001122', 'ES9121000418450200051332', TRUE, 2000.00, 1, 15000.00, 1, NULL, 2),
(2, 'Edificio Triana Río', 'Calle Betis 22, Sevilla', 'H41998877', 'ES1200491500051234567892', FALSE, 900.00, 1, 6500.00, 6, NULL, 7);

-- 3. INMUEBLES (Suma de coeficientes de Comunidad 1 = 100.000% según RN-006)
-- Tipos: 1=Piso, 2=Garage, 3=Trastero, 4=Empresa
INSERT INTO Inmueble (id, referenciacatastral, bloque, planta, `Número`, `coeficientedeParticipación`, Comunidad, Tipo) VALUES
(1, '9872023VH5797S0001WX', 'A', '1', 'A', 22.500, 1, 1),
(2, '9872023VH5797S0002ED', 'A', '1', 'B', 22.500, 1, 1),
(3, '9872023VH5797S0003RF', 'A', '2', 'A', 25.000, 1, 1),
(4, '9872023VH5797S0004TG', 'A', '-1', 'P-01', 5.000, 1, 2),
(5, '9872023VH5797S0005YH', 'A', '-1', 'T-01', 2.500, 1, 3),
(6, '9872023VH5797S0006UJ', 'A', 'Bajo', 'Local-1', 22.500, 1, 4),
(7, '1122334TG4311N0001AB', NULL, '1', '1', 50.000, 2, 1),
(8, '1122334TG4311N0002CD', NULL, '2', '2', 50.000, 2, 1);

-- Actualizamos inmueble principal en Propietario y poblar relación N:M (I-P) con copropiedad en Inmueble 3
UPDATE Propietario SET Inmueble = 1 WHERE id = 1;
UPDATE Propietario SET Inmueble = 2 WHERE id = 2;
UPDATE Propietario SET Inmueble = 3 WHERE id IN (3, 4);
UPDATE Propietario SET Inmueble = 6 WHERE id = 5;
UPDATE Propietario SET Inmueble = 7 WHERE id = 6;
UPDATE Propietario SET Inmueble = 8 WHERE id = 7;

INSERT INTO `I-P` (Inmueble, Propietario) VALUES
(1, 1),
(4, 1), -- Carlos tiene piso y garaje
(2, 2),
(5, 2), -- Elena tiene piso y trastero
(3, 3), -- Javier y Lucía son copropietarios del 2ºA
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
(1, FALSE, NULL, 1, 1, 1), -- Asistencia directa
(2, FALSE, NULL, 2, 1, 2), -- Asistencia directa
(3, TRUE, 1, 3, 1, 3),    -- Delegada: Javier delega en Carlos (RN-010)
(4, FALSE, NULL, 5, 1, 6), -- Asistencia directa
(5, FALSE, NULL, 6, 2, 7);

INSERT INTO Tema (id, Tema, descripcion, aceptado, Acta) VALUES
(1, 'Derrama impermeabilización cubierta', 'Aprobación de derrama extraordinaria para reparar filtraciones en la azotea.', TRUE, 1),
(2, 'Instalación de placas solares', 'Estudio de viabilidad para autoconsumo comunitario.', FALSE, 1),
(3, 'Pintura de portal y escalera', 'Renovación de pintura plástica en zonas comunes.', TRUE, 2);

INSERT INTO Intervencion (id, texto, Asistente, Tema) VALUES
(1, 'Se presentan tres presupuestos; el de Impermeabilizaciones Andaluzas ofrece 10 años de garantía.', 1, 1),
(2, 'Estoy de acuerdo en acometer la obra antes de las lluvias de primavera.', 2, 1),
(3, 'Propongo posponer las placas solares hasta amortizar la derrama de la cubierta.', 4, 2);

-- 5. CUOTAS EXTRA, CANTIDADES DEBIDAS E INGRESOS DE VECINOS
INSERT INTO `Cuota extra` (id, `fecha inicio`, `fecha fin`, importe, comunidad, Tema) VALUES
(1, '2026-03-01', '2026-05-31', 150.00, 1, 1),
(2, '2026-03-01', '2026-04-30', 80.00, 2, 3);

-- Deudas previas de varios periodos (YYYYMM)
INSERT INTO `Cantidad debida` (id, periodo, cantidad, inmueble) VALUES
(1, 202601, 450.00, 1),
(2, 202602, 450.00, 1),
(3, 202601, 500.00, 3),
(4, 202602, 500.00, 3),
(5, 202603, 650.00, 3), -- Inmueble 3 acumula 1650 EUR (> 1000 EUR para alerta RN-007)
(6, 202601, 450.00, 7);

-- Ingresos: el ingreso de 600 EUR en Inmueble 1 saldará 202601 (450 EUR) y dejará 202602 en 300 EUR (Trigger RN-009)
INSERT INTO IngresoVecino (id, fecha, cantidad, concepto, Propietario, Inmueble) VALUES
(1, '2026-02-15 10:20:00', 600.00, 'Transferencia cuotas enero y parcial febrero', 1, 1),
(2, '2026-02-18 12:00:00', 450.00, 'Pago cuota enero', 6, 7);

-- 6. PROVEEDORES, CONTRATOS Y SERVICIOS
INSERT INTO Proveedor (id, NIFCIF, nombre, tlf, correo, Comunidad) VALUES
(1, 'B41223344', 'Ascensores Giralda S.L.', '954001122', 'mantenimiento@ascensoresgiralda.es', 1),
(2, 'B41556677', 'Limpiezas Guadalquivir S.L.', '954334455', 'info@limpiezasguadalquivir.es', 1),
(3, 'B41889900', 'Impermeabilizaciones Andaluzas S.A.', '954667788', 'obras@impandaluzas.es', 1),
(4, 'B41774411', 'Electricidad Triana S.L.', '954998877', 'averias@electriana.es', 2);

INSERT INTO `C-P` (comunidad, Proveedor) VALUES
(1, 1), (1, 2), (1, 3), (2, 2), (2, 4);

INSERT INTO TipoContrato (id, nombre) VALUES
(1, 'Mantenimiento de ascensores'),
(2, 'Limpieza de zonas comunes'),
(3, 'Obras y rehabilitación'),
(4, 'Instalaciones eléctricas');

INSERT INTO `S-C` (`Tipo de empresa`, Subcontrata) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4);

INSERT INTO Contrato (id, numeroReferencia, periodo, fechaInicio, fechaFin, Proveedor, tipo, Comunidad) VALUES
(1, 'CTR-2026-001', 12, '2026-01-01', '2026-12-31', 1, 1, 1),
(2, 'CTR-2026-002', 12, '2026-01-01', NULL, 2, 2, 1),
(3, 'CTR-2026-003', 12, '2026-01-01', '2026-12-31', 4, 4, 2);

-- Estados Servicio (`Enum Servicio`): 1=Nosolicitado, 2=Solicitado, 3=Activo, 4=Realizado
INSERT INTO Servicio (id, nombre, descripcion, fechaInicio, fechaFin, presupuesto, estado, comunidad, proveedor, Contrato) VALUES
(1, 'Revisión mensual ascensor portal A', 'Mantenimiento preventivo obligatorio', '2026-01-01', '2026-12-31', 1800.00, 3, 1, 1, 1),
(2, 'Limpieza semanal portal y garaje', 'Limpieza de escaleras, cristales y sótano', '2026-01-01', NULL, 4200.00, 3, 1, 2, 2),
(3, 'Impermeabilización terraza cubierta', 'Aplicación de lámina asfáltica y prueba de estanqueidad', '2026-03-05', '2026-03-20', 3600.00, 4, 1, 3, NULL),
(4, 'Revisión cuadro eléctrico general', 'Inspección de diferenciales y alumbrado', '2026-02-01', '2026-02-02', 450.00, 4, 2, 4, 3);

-- 7. INCIDENCIAS Y FACTURAS
INSERT INTO Incidencias (id, fechaComunicacion, descripcion, estado, fechaResolucion, solucion, `Inmueble asociado`, Subcontrata, Comunidad, Factura, Servicio) VALUES
(1, '2026-02-20 09:15:00', 'Goteras en techo del 2ºA procedentes de cubierta', 'Resuelta', '2026-03-20 17:00:00', 'Impermeabilizada la cubierta comunitaria', 3, 3, 1, NULL, 3),
(2, '2026-03-25 18:40:00', 'Fallo en luz automática del descansillo 1ª planta', 'Abierta', NULL, NULL, 7, 4, 2, NULL, NULL);

INSERT INTO Factura (id, esPresupuesto, numero, fecha, fechaPago, concepto, importe, Comunidad, servicio, Proveedor, Incidencia) VALUES
(1, FALSE, 'FAC-2026-101', '2026-01-31', '2026-02-05', 'Cuota mantenimiento ascensor enero 2026', 150.00, 1, 1, 1, NULL),
(2, FALSE, 'FAC-2026-102', '2026-02-28', '2026-03-04', 'Cuota limpieza febrero 2026', 350.00, 1, 2, 2, NULL),
(3, FALSE, 'FAC-2026-508', '2026-03-21', '2026-03-25', 'Obra impermeabilización cubierta', 3600.00, 1, 3, 3, 1),
(4, TRUE,  'PRES-2026-09', '2026-03-26', NULL, 'Presupuesto reparación luminaria descansillo', 120.00, 2, NULL, 4, 2),
(5, FALSE, 'FAC-2026-210', '2026-02-03', NULL, 'Revisión cuadro eléctrico general', 450.00, 2, 4, 4, NULL);

UPDATE Incidencias SET Factura = 3 WHERE id = 1;