-- 1. El primer usuario que hizo el primer alquiler en la empresa

SELECT clientes.nombre
FROM contratos
JOIN clientes on contratos.clienteId = clientes.id
ORDER BY contratos.fechaContrato ASC
LIMIT 1;


-- 2. Vehículo de tipo moto con matricula que comienza por 1

SELECT vehiculos.*
FROM vehiculos
WHERE vehiculos.tipoVehiculo = "MOTO"
AND vehiculos.matrícula LIKE "1%";

-- 3. El vehículo que más veces se ha alquilado 

SELECT vehiculos.*, COUNT(contratos.id) as recuento
FROM vehiculos
JOIN contratos ON vehiculos.id = contratos.vehiculoId
GROUP BY vehiculos.id
ORDER BY recuento DESC
LIMIT 1;

-- 4. Los clientes que tienen al menos una incidencia de gravedad "alta", sin que salgan repetidos. 

SELECT DISTINCT clientes.nombre, clientes.apellido1, clientes.apellido2
FROM clientes
JOIN contratos ON contratos.clienteId = clientes.id
JOIN incidencias ON incidencias.contratoId = contratos.id
WHERE incidencias.gravedad = 'ALTA';

-- 5: Ingresos totales (suma de cuotas) por tipo de vehículo 
select vehiculos.tipoVehiculo, COUNT(contratos.id) as numContratos, SUM(contratos.cuota) as ingresos
from vehiculos
join contratos on contratos.vehiculoId = vehiculos.id
group by vehiculos.tipoVehiculo
order by ingresos desc;

-- 6: El vehículo de tipo OTRO que más ingresos ha generado y su matrícula comienza por 0

SELECT vehiculos.*, SUM(contratos.cuota) as ingresos
FROM vehiculos
join contratos on contratos.vehiculoId = vehiculos.id
WHERE vehiculos.tipoVehiculo = "OTRO"
AND  vehiculos.matrícula LIKE "0%"
GROUP BY vehiculos.id -- Aqui es donde da paso al select.
ORDER BY ingresos desc
LIMIT 1;


-- 7: El cliente que más ingresos ha generado para nuestra empresa

SELECT clientes.*, SUM(contratos.cuota) as ingresos
FROM clientes
JOIN contratos on contratos.clienteId  = clientes.id
GROUP BY clientes.id 
ORDER BY ingresos DESC 
LIMIT 1;

-- 8: Clientes con tipo de vehiculo "Otro" ordenados por edad

SELECT clientes.*, vehiculos.tipoVehiculo 
FROM clientes
JOIN contratos ON clientes.id = contratos.clienteId 
JOIN vehiculos ON vehiculos.id = contratos.vehiculoId 
WHERE tipoVehiculo = "OTRO"
GROUP BY clienteId
ORDER BY clientes.fechaNacimiento ASC;

-- 9: Contratos trienales cuyo dueño ha tenido al menos una incidencia MODERADA
SELECT contratos.*, clientes.nombre, clientes.apellido1
FROM contratos
JOIN clientes ON contratos.clienteId = clientes.id
WHERE contratos.tipoContrato = 'TRIENAL'
AND EXISTS (
    SELECT *
    FROM incidencias
    JOIN contratos C ON incidencias.contratoId = C.id
    WHERE C.clienteId = clientes.id
    AND incidencias.gravedad = 'MODERADA'
);

-- 10: El color de vehículo más común entre los 10 vehículos más alquilados
SELECT MasAlquilados.color, COUNT(*) AS numVehiculos
FROM (
    SELECT vehiculos.id, vehiculos.color, COUNT(contratos.id) AS recuento
    FROM vehiculos
    JOIN contratos ON contratos.vehiculoId = vehiculos.id
    GROUP BY vehiculos.id
    ORDER BY recuento DESC
    LIMIT 10
) MasAlquilados
GROUP BY MasAlquilados.color
ORDER BY numVehiculos DESC
LIMIT 1;
