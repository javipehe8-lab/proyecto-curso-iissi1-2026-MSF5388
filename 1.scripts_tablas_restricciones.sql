DROP TABLE IF EXISTS incidencias;
DROP TABLE IF EXISTS contratos;
DROP TABLE IF EXISTS vehiculos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS administradores;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
    id INT NOT NULL AUTO_INCREMENT,
    correo VARCHAR(100) NOT NULL,
    contraseña VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE (correo),
    CONSTRAINT formatoCorreo CHECK (correo LIKE '%_@_%._%')
);

CREATE TABLE administradores (
    id INT NOT NULL AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    tokenAdministrador VARCHAR(64) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE (usuarioId),
    UNIQUE (tokenAdministrador)
);

CREATE TABLE clientes (
    id INT NOT NULL AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    dni CHAR(9) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellido1 VARCHAR(50) NOT NULL,
    apellido2 VARCHAR(50),
    fechaNacimiento DATE NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE (usuarioId),
    UNIQUE (dni),
    CONSTRAINT formatoDni CHECK (dni REGEXP '^[0-9]{8}[A-Z]$')
);

CREATE TABLE vehiculos (
    id INT NOT NULL AUTO_INCREMENT,
    matrícula CHAR(7) NOT NULL,
    modelo VARCHAR(100) NOT NULL,
    color VARCHAR(30) NOT NULL,
    tipoVehiculo ENUM('COCHE', 'MOTO', 'OTRO') NOT NULL,
    PRIMARY KEY (id),
    UNIQUE (matrícula),
    CONSTRAINT formatoMatricula CHECK (matrícula REGEXP '^[0-9]{4}[A-Z]{3}$')
);

CREATE TABLE contratos (
    id INT NOT NULL AUTO_INCREMENT,
    clienteId INT NOT NULL,
    vehiculoId INT NOT NULL,
    fechaContrato DATE NOT NULL,
    fechaExpiracion DATE NOT NULL,
    tipoContrato ENUM('ANUAL', 'BIENAL', 'TRIENAL') NOT NULL,
    cuota DECIMAL(8,2) NOT NULL,
    tipoSeguro ENUM('BASICO', 'COMPLETO'),
    PRIMARY KEY (id),
    FOREIGN KEY (clienteId) REFERENCES clientes(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (vehiculoId) REFERENCES vehiculos(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE (vehiculoId, fechaContrato),
    CONSTRAINT cuotaPositiva CHECK (cuota > 0),
    CONSTRAINT fechasContrato CHECK (fechaExpiracion > fechaContrato)
);

CREATE TABLE incidencias (
    id INT NOT NULL AUTO_INCREMENT,
    contratoId INT NOT NULL,
    fecha DATE NOT NULL,
    gravedad ENUM('LEVE', 'MODERADA', 'ALTA') NOT NULL,
    descripción VARCHAR(500) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (contratoId) REFERENCES contratos(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
