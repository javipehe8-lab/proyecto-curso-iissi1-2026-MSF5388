-- funciones

-- Devuelve la edad que tiene una persona en una fecha dada
-- (R.F.01.03, R.N.02 y R.N.03)
DELIMITER //
CREATE OR REPLACE FUNCTION fEdad(fechaNacimiento DATE, fecha DATE) RETURNS INT
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, fechaNacimiento, fecha);
END //
DELIMITER ;

-- Devuelve el número de contratos vigentes de un cliente
-- (contratos cuya fecha de expiración es posterior a la fecha actual) (R.N.04)
DELIMITER //
CREATE OR REPLACE FUNCTION fContratosVigentes(cId INT) RETURNS INT
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM contratos
        WHERE contratos.clienteId = cId
            AND contratos.fechaExpiracion > CURDATE()
    );
END //
DELIMITER ;

-- Indica si un cliente está bloqueado porque alguno de sus contratos acumula
-- una incidencia alta, tres moderadas, cinco leves, o dos moderadas y dos leves (R.N.05)
DELIMITER //
CREATE OR REPLACE FUNCTION fClienteBloqueado(cId INT) RETURNS BOOLEAN
BEGIN
    RETURN EXISTS (
        SELECT incidencias.contratoId
        FROM incidencias
        JOIN contratos ON incidencias.contratoId = contratos.id
        WHERE contratos.clienteId = cId
        GROUP BY incidencias.contratoId
        HAVING SUM(incidencias.gravedad = 'ALTA') >= 1
            OR SUM(incidencias.gravedad = 'MODERADA') >= 3
            OR SUM(incidencias.gravedad = 'LEVE') >= 5
            OR (SUM(incidencias.gravedad = 'MODERADA') >= 2
                AND SUM(incidencias.gravedad = 'LEVE') >= 2)
    );
END //
DELIMITER ;

-- Indica si un vehículo está disponible, es decir, si no tiene ningún contrato vigente
-- (contratos cuya fecha de expiración es posterior a la fecha actual) (R.F.02.01)
DELIMITER //
CREATE OR REPLACE FUNCTION fVehiculoDisponible(vId INT) RETURNS BOOLEAN
BEGIN
    RETURN NOT EXISTS (
        SELECT *
        FROM contratos
        WHERE contratos.vehiculoId = vId
            AND contratos.fechaExpiracion > CURDATE()
    );
END //
DELIMITER ;

-- Indica si el correo y la contraseña introducidos corresponden a un usuario (R.F.05.01)
DELIMITER //
CREATE OR REPLACE FUNCTION fCredencialesCorrectas(pCorreo VARCHAR(100), pContraseña VARCHAR(255))
    RETURNS BOOLEAN
BEGIN
    RETURN EXISTS (
        SELECT *
        FROM usuarios
        WHERE usuarios.correo = pCorreo
            AND usuarios.contraseña = pContraseña
    );
END //
DELIMITER ;


-- procedimientos 

-- R.F.01.04. Registrarse como cliente
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarCliente(pCorreo VARCHAR(100), pContraseña VARCHAR(255),
    pDni CHAR(9), pNombre VARCHAR(50), pApellido1 VARCHAR(50), pApellido2 VARCHAR(50),
    pFechaNacimiento DATE)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    INSERT INTO usuarios (correo, contraseña) VALUES (pCorreo, pContraseña);
    INSERT INTO clientes (usuarioId, dni, nombre, apellido1, apellido2, fechaNacimiento)
        VALUES (LAST_INSERT_ID(), pDni, pNombre, pApellido1, pApellido2, pFechaNacimiento);
    COMMIT;
END //
DELIMITER ;

-- R.F.06.02. Dar de alta un administrador
DELIMITER //
CREATE OR REPLACE PROCEDURE pAltaAdministrador(pCorreo VARCHAR(100), pContraseña VARCHAR(255),
    pToken VARCHAR(64))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    INSERT INTO usuarios (correo, contraseña) VALUES (pCorreo, pContraseña);
    INSERT INTO administradores (usuarioId, tokenAdministrador) VALUES (LAST_INSERT_ID(), pToken);
    COMMIT;
END //
DELIMITER ;

-- R.F.03.01. Formalizar un contrato

DELIMITER //
CREATE OR REPLACE PROCEDURE pFormalizarContrato(pClienteId INT, pVehiculoId INT,
    pFechaContrato DATE, pTipoContrato VARCHAR(10), pCuota DECIMAL(8,2), pTipoSeguro VARCHAR(10))
BEGIN
    DECLARE años INT;
    IF (pFechaContrato IS NULL) THEN
        SET pFechaContrato = CURDATE();
    END IF;
    SET años = CASE pTipoContrato
        WHEN 'ANUAL' THEN 1
        WHEN 'BIENAL' THEN 2
        WHEN 'TRIENAL' THEN 3
    END;
    INSERT INTO contratos (clienteId, vehiculoId, fechaContrato, fechaExpiracion, tipoContrato, cuota, tipoSeguro)
        VALUES (pClienteId, pVehiculoId, pFechaContrato, DATE_ADD(pFechaContrato, INTERVAL años YEAR),
            pTipoContrato, pCuota, pTipoSeguro);
END //
DELIMITER ;

-- R.F.04.01. Registrar una incidencia

DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarIncidencia(pContratoId INT, pFecha DATE,
    pGravedad VARCHAR(10), pDescripcion VARCHAR(500))
BEGIN
    IF (pFecha IS NULL) THEN
        SET pFecha = CURDATE();
    END IF;
    INSERT INTO incidencias (contratoId, fecha, gravedad, descripción)
        VALUES (pContratoId, pFecha, pGravedad, pDescripcion);
END //
DELIMITER ;

-- R.F.02.03. Dar de alta un vehículo

DELIMITER //
CREATE OR REPLACE PROCEDURE pAltaVehiculo(pMatricula CHAR(7), pModelo VARCHAR(100),
    pColor VARCHAR(30), pTipoVehiculo VARCHAR(10))
BEGIN
    INSERT INTO vehiculos (matrícula, modelo, color, tipoVehiculo)
        VALUES (pMatricula, pModelo, pColor, pTipoVehiculo);
END //
DELIMITER ;


