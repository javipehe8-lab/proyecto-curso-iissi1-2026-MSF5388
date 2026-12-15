-- R.N.01. Contratos sin solapamiento
DELIMITER //
CREATE OR REPLACE TRIGGER tContratosSinSolapamiento
BEFORE INSERT ON contratos
FOR EACH ROW
BEGIN
    DECLARE n INT;
    SET n = (SELECT COUNT(*)
            FROM contratos
            WHERE contratos.vehiculoId = new.vehiculoId
                AND contratos.fechaContrato < new.fechaExpiracion
                AND new.fechaContrato < contratos.fechaExpiracion);
    IF (n >= 1) THEN
        SIGNAL SQLSTATE '45001' SET MESSAGE_TEXT =
        'Un vehículo no puede tener dos contratos cuyos periodos se solapen';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE TRIGGER tContratosSinSolapamientoUpdate
BEFORE UPDATE ON contratos
FOR EACH ROW
BEGIN
    DECLARE n INT;
    SET n = (SELECT COUNT(*)
            FROM contratos
            WHERE contratos.vehiculoId = new.vehiculoId
                AND contratos.id <> new.id
                AND contratos.fechaContrato < new.fechaExpiracion
                AND new.fechaContrato < contratos.fechaExpiracion);
    IF (n >= 1) THEN
        SIGNAL SQLSTATE '45001' SET MESSAGE_TEXT =
        'Un vehículo no puede tener dos contratos cuyos periodos se solapen';
    END IF;
END //
DELIMITER ;

-- R.N.02. Seguro básico limitado por edad
DELIMITER //
CREATE OR REPLACE TRIGGER tSeguroBasicoPorEdad
BEFORE INSERT ON contratos
FOR EACH ROW
BEGIN
    DECLARE nacimiento DATE;
    SET nacimiento = (SELECT clientes.fechaNacimiento
                    FROM clientes
                    WHERE clientes.id = new.clienteId);
    IF (new.tipoSeguro = 'BASICO' AND fEdad(nacimiento, new.fechaContrato) < 25) THEN
        SIGNAL SQLSTATE '45002' SET MESSAGE_TEXT =
        'Un cliente menor de 25 años no puede contratar el seguro básico';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE TRIGGER tSeguroBasicoPorEdadUpdate
BEFORE UPDATE ON contratos
FOR EACH ROW
BEGIN
    DECLARE nacimiento DATE;
    SET nacimiento = (SELECT clientes.fechaNacimiento
                    FROM clientes
                    WHERE clientes.id = new.clienteId);
    IF (new.tipoSeguro = 'BASICO' AND fEdad(nacimiento, new.fechaContrato) < 25) THEN
        SIGNAL SQLSTATE '45002' SET MESSAGE_TEXT =
        'Un cliente menor de 25 años no puede contratar el seguro básico';
    END IF;
END //
DELIMITER ;

-- R.N.03. Mayoría de edad
DELIMITER //
CREATE OR REPLACE TRIGGER tMayoriaDeEdad
BEFORE INSERT ON clientes
FOR EACH ROW
BEGIN
    IF (fEdad(new.fechaNacimiento, CURDATE()) < 18) THEN
        SIGNAL SQLSTATE '45003' SET MESSAGE_TEXT =
        'Un cliente debe tener al menos 18 años para registrarse';
    END IF;
END //
DELIMITER ;

-- R.N.04. Límite de contratos vigentes
DELIMITER //
CREATE OR REPLACE TRIGGER tLimiteContratosVigentes
BEFORE INSERT ON contratos
FOR EACH ROW
BEGIN
    IF (fContratosVigentes(new.clienteId) >= 3) THEN
        SIGNAL SQLSTATE '45004' SET MESSAGE_TEXT =
        'Un cliente no puede tener más de tres contratos vigentes a la vez';
    END IF;
END //
DELIMITER ;

-- R.N.05. Bloqueo por acumulación de incidencias
-- Impide formalizar nuevos contratos
DELIMITER //
CREATE OR REPLACE TRIGGER tBloqueoPorIncidencias
BEFORE INSERT ON contratos
FOR EACH ROW
BEGIN
    IF (fClienteBloqueado(new.clienteId)) THEN
        SIGNAL SQLSTATE '45005' SET MESSAGE_TEXT =
        'El cliente está bloqueado por acumulación de incidencias y no puede formalizar nuevos contratos';
    END IF;
END //
DELIMITER ;

-- Impide renovar los existentes (ampliar su fecha de expiración)
DELIMITER //
CREATE OR REPLACE TRIGGER tBloqueoPorIncidenciasUpdate
BEFORE UPDATE ON contratos
FOR EACH ROW
BEGIN
    IF (new.fechaExpiracion > old.fechaExpiracion AND fClienteBloqueado(new.clienteId)) THEN
        SIGNAL SQLSTATE '45005' SET MESSAGE_TEXT =
        'El cliente está bloqueado por acumulación de incidencias y no puede renovar sus contratos';
    END IF;
END //
DELIMITER ;

-- Jerarquía disjunta: un usuario no puede ser cliente y administrador a la vez
DELIMITER //
CREATE OR REPLACE TRIGGER tClienteNoAdministrador
BEFORE INSERT ON clientes
FOR EACH ROW
BEGIN
    IF (EXISTS (SELECT * FROM administradores WHERE administradores.usuarioId = new.usuarioId)) THEN
        SIGNAL SQLSTATE '45006' SET MESSAGE_TEXT =
        'Un usuario no puede ser cliente y administrador a la vez';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE TRIGGER tAdministradorNoCliente
BEFORE INSERT ON administradores
FOR EACH ROW
BEGIN
    IF (EXISTS (SELECT * FROM clientes WHERE clientes.usuarioId = new.usuarioId)) THEN
        SIGNAL SQLSTATE '45006' SET MESSAGE_TEXT =
        'Un usuario no puede ser cliente y administrador a la vez';
    END IF;
END //
DELIMITER ;

