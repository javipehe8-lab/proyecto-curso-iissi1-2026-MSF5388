-- 1. Obtenga el primer usuario que hizo el primer alquiler en la empresa --

SELECT clientes.nombre
FROM contratos
JOIN clientes on contratos.clienteId = clientes.id
ORDER BY contratos.fechaContrato ASC
LIMIT 1;


-- 2. Obtenga el contrato, con el cliente, con la primera cuota mas baja que el promedio de ellas --

SELECT contratos.*, clientes.nombre
FROM contratos
JOIN clientes ON contratos.clienteId = clientes.id
WHERE contratos.cuota < (SELECT AVG(contratos.cuota) FROM contratos)
ORDER BY contratos.cuota DESC
limit 1;

-- 3. Obtenga el vehículo que más veces se ha alquilado --

SELECT vehiculos.*, COUNT(contratos.id) as recuento
FROM vehiculos
JOIN contratos ON vehiculos.id = contratos.vehiculoId
GROUP BY vehiculos.id
ORDER BY recuento DESC
LIMIT 1;

-- 4. Obtenga los clientes (nombre y apellidos) que tienen al menos una incidencia de gravedad "alta", sin que salgan repetidos. --

SELECT DISTINCT clientes.nombre, clientes.apellido1, clientes.apellido2
FROM clientes
JOIN contratos ON contratos.clienteId = clientes.id
JOIN incidencias ON incidencias.contratoId = contratos.id
WHERE incidencias.gravedad = 'ALTA';

-- 5: ingresos totales (suma de cuotas) por tipo de vehículo --
select vehiculos.tipoVehiculo, COUNT(contratos.id) as numContratos, SUM(contratos.cuota) as ingresos
from vehiculos
join contratos on contratos.vehiculoId = vehiculos.id
group by vehiculos.tipoVehiculo
order by ingresos desc;
