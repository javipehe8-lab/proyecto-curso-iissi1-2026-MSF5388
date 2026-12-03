INSERT INTO usuarios (correo, contraseña) VALUES
    ('admin1@rentingus.com', 'admin1234'),
    ('admin2@rentingus.com', 'admin5678'),
    ('ram.altman@correo.com', 'clave1111'),
    ('dario.amodei@correo.com', 'clave2222'),
    ('antonio.lobato@correo.com', 'clave3333'),
    ('cristobal.soria@correo.com', 'clave4444'),
    ('lucia.martin@correo.com', 'clave5555'),
    ('elena.gomez@correo.com', 'clave6666');

INSERT INTO administradores (usuarioId, tokenAdministrador) VALUES
    (1, 'TOKEN-ADM-0001'),
    (2, 'TOKEN-ADM-0002');

INSERT INTO clientes (usuarioId, dni, nombre, apellido1, apellido2, fechaNacimiento) VALUES
    (3, '12345678Z', 'Ram', 'Altman', NULL, '1990-04-22'),
    (4, '23456789D', 'Dario', 'Amodei', NULL, '1983-01-15'),
    (5, '34567890V', 'Antonio', 'Lobato', 'García', '1995-02-14'),
    (6, '45678901G', 'Cristóbal', 'Soria', 'Pérez', '2003-05-10'),
    (7, '56789012B', 'Lucía', 'Martín', 'Ruiz', '2004-11-03'),
    (8, '67890123N', 'Elena', 'Gómez', 'Vidal', '1978-07-30');

INSERT INTO vehiculos (matrícula, modelo, color, tipoVehiculo) VALUES
    ('1234ABC', 'Seat León', 'Blanco', 'COCHE'),
    ('5678BBC', 'Lamborghini Veneno', 'Gris', 'COCHE'),
    ('2345BCD', 'Toyota Corolla', 'Azul', 'COCHE'),
    ('3456CDF', 'Volkswagen Golf', 'Negro', 'COCHE'),
    ('4567DFG', 'Yamaha MT-07', 'Rojo', 'MOTO'),
    ('6789FGH', 'Renault Clio', 'Blanco', 'COCHE'),
    ('7890GHJ', 'Kia Sportage', 'Gris', 'COCHE'),
    ('8901HJK', 'Honda CB500F', 'Negro', 'MOTO'),
    ('9012JKL', 'Peugeot 208', 'Amarillo', 'COCHE'),
    ('0123KLM', 'Renault Kangoo', 'Blanco', 'OTRO'),
    ('1357LMN', 'Kawasaki Z650', 'Verde', 'MOTO'),
    ('2468MNP', 'Vespa Primavera', 'Azul', 'MOTO');

INSERT INTO contratos (clienteId, vehiculoId, fechaContrato, fechaExpiracion, tipoContrato, cuota, tipoSeguro) VALUES
    -- Ram Altman: un contrato finalizado y otro vigente sobre el mismo vehículo
    (1, 1, '2024-01-01', '2025-01-01', 'ANUAL', 4200.00, 'BASICO'),
    (1, 1, '2026-01-01', '2027-01-01', 'ANUAL', 4800.00, 'COMPLETO'),
    -- Dario Amodei: tres contratos vigentes (límite de la R.N.04)
    (2, 3, '2025-06-01', '2027-06-01', 'BIENAL', 7600.00, 'COMPLETO'),
    (2, 8, '2026-10-01', '2029-10-01', 'TRIENAL', 6600.00, 'BASICO'),
    (2, 11, '2026-11-01', '2027-11-01', 'ANUAL', 2900.00, 'COMPLETO'),
    -- Antonio Lobato: escenario de prueba con seguro básico
    (3, 2, '2026-03-01', '2027-03-01', 'ANUAL', 25000.00, 'BASICO'),
    (3, 10, '2025-04-01', '2026-04-01', 'ANUAL', 3000.00, NULL),
    -- Cristóbal Soria: menor de 25 años, con seguro completo
    (4, 4, '2026-09-01', '2027-09-01', 'ANUAL', 5200.00, 'COMPLETO'),
    -- Lucía Martín: menor de 25 años, contrato próximo a expirar
    (5, 5, '2025-12-20', '2026-12-20', 'ANUAL', 2400.00, 'COMPLETO'),
    -- Elena Gómez: un contrato finalizado sin seguro y otro vigente
    (6, 6, '2023-05-01', '2026-05-01', 'TRIENAL', 9000.00, NULL),
    (6, 7, '2026-02-01', '2028-02-01', 'BIENAL', 8800.00, 'BASICO');

INSERT INTO incidencias (contratoId, fecha, gravedad, descripción) VALUES
    (1, '2024-06-15', 'LEVE', 'Rayón en el parachoques trasero'),
    (2, '2026-03-10', 'LEVE', 'Multa por estacionamiento indebido'),
    (2, '2026-08-22', 'LEVE', 'Retrovisor derecho roto'),
    (3, '2025-11-05', 'MODERADA', 'Golpe lateral en un aparcamiento'),
    (3, '2026-04-18', 'MODERADA', 'Multa por exceso de velocidad'),
    (6, '2026-05-02', 'LEVE', 'Multa por exceso de velocidad en zona urbana'),
    -- Elena Gómez queda bloqueada por la R.N.05
    (10, '2026-03-14', 'ALTA', 'Accidente con daños graves en la parte delantera');
