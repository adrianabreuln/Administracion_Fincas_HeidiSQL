-- Administración de fincas. Usuarios y permisos de MariaDB.
-- Ejecutar con una cuenta administradora después de crear las tablas de gestoria_bd.
-- Los nombres de tablas y columnas siguen el modelo conceptual. Si cambian en el
-- DDL, ajustar los GRANT a los identificadores de los CREATE TABLE correspondientes.
-- Sustituir los cinco marcadores de contraseña en una copia local antes de
-- ejecutarla. Mantener los marcadores en el repositorio.
-- Las cuentas están configuradas para conexiones locales.

-- 1. Roles de los cuatro perfiles del apartado 3.1.
CREATE ROLE rol_administradora;
CREATE ROLE rol_contable;
CREATE ROLE rol_ingeniero;
CREATE ROLE rol_administrativo;

-- 2. Permisos de consulta.
-- Se escapa el guion bajo para que el privilegio se aplique a gestoria_bd.
GRANT SELECT ON `gestoria\_bd`.* TO rol_administradora;

GRANT SELECT ON gestoria_bd.comunidad TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.inmueble TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.propietario TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.titularidad TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.propietario_telefono TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.propietario_correo TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.proveedor TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.contrato TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.servicio TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.incidencia TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.cuota TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.factura TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.anotacion_contable TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.acta TO rol_contable, rol_ingeniero, rol_administrativo;
GRANT SELECT ON gestoria_bd.asistencia TO rol_contable, rol_ingeniero, rol_administrativo;

-- 3. Permisos de escritura.

-- Administradora de fincas colegiada.
GRANT INSERT, UPDATE ON gestoria_bd.comunidad TO rol_administradora;
GRANT INSERT, UPDATE ON gestoria_bd.inmueble TO rol_administradora;
GRANT INSERT, UPDATE ON gestoria_bd.propietario TO rol_administradora;
GRANT INSERT, UPDATE ON gestoria_bd.titularidad TO rol_administradora;
GRANT INSERT, UPDATE ON gestoria_bd.proveedor TO rol_administradora;
GRANT UPDATE ON gestoria_bd.anotacion_contable TO rol_administradora;
GRANT INSERT ON gestoria_bd.gasto_administracion TO rol_administradora;

-- Contable.
GRANT INSERT, UPDATE ON gestoria_bd.anotacion_contable TO rol_contable;

-- Ingeniero de organización.
GRANT INSERT, UPDATE ON gestoria_bd.servicio TO rol_ingeniero;
GRANT INSERT, UPDATE (estado, fecha_resolucion, solucion)
    ON gestoria_bd.incidencia TO rol_ingeniero;

-- Personal administrativo.
GRANT UPDATE (nif, nombre_apellidos_o_razon_social, direccion)
    ON gestoria_bd.propietario TO rol_administrativo;

-- Alta y corrección de contactos pertenecientes a propietarios existentes.
-- Las tablas de contactos referencian al propietario mediante una clave foránea.
GRANT INSERT, UPDATE (telefono)
    ON gestoria_bd.propietario_telefono TO rol_administradora, rol_administrativo;
GRANT INSERT, UPDATE (correo)
    ON gestoria_bd.propietario_correo TO rol_administradora, rol_administrativo;

-- 4. Una cuenta individual por empleado.
CREATE USER 'fincas_administradora'@'localhost' IDENTIFIED BY '<CLAVE_1>';
CREATE USER 'fincas_contable'@'localhost' IDENTIFIED BY '<CLAVE_2>';
CREATE USER 'fincas_ingeniero'@'localhost' IDENTIFIED BY '<CLAVE_3>';
CREATE USER 'fincas_administrativo_1'@'localhost' IDENTIFIED BY '<CLAVE_4>';
CREATE USER 'fincas_administrativo_2'@'localhost' IDENTIFIED BY '<CLAVE_5>';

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

-- Comprobación desde una conexión como fincas_administrativo_1.
-- SELECT CURRENT_ROLE();
-- UPDATE gestoria_bd.propietario SET direccion = direccion WHERE 1 = 0;
-- UPDATE gestoria_bd.anotacion_contable SET importe = importe WHERE 1 = 0;
-- Debe mostrarse rol_administrativo, ejecutarse el primer UPDATE con cero
-- filas afectadas y rechazarse el segundo UPDATE por falta de permisos.
