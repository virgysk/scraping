-- PENDIENTE DE SOAT/RTM
SELECT DISTINCT p.nro_placa
FROM operacion.placas p
JOIN operacion.lotes l
ON p.id_lote_fk = l.id_lote
JOIN suscripcion.clientes cl
ON l.id_cliente_fk = cl.id_cliente
   AND cl.estado
WHERE p.estado = 'P'
AND NOT p.soat_rtm

-- PENDIENTE DE VEHICULO
SELECT DISTINCT nro_placa
FROM operacion.placas
JOIN operacion.lotes l
ON p.id_lote_fk = l.id_lote
JOIN suscripcion.clientes cl
ON l.id_cliente_fk = cl.id_cliente
   AND cl.estado
WHERE estado = 'P'
AND NOT automotor

-- PENDIENTES PROPIETARIOS
SELECT p.nro_placa,td.id_tipo_doc,pr.numero_documento
FROM operacion.placas p
JOIN operacion.lotes l
ON p.id_lote_fk = l.id_lote
JOIN suscripcion.clientes cl
ON l.id_cliente_fk = cl.id_cliente
   AND cl.estado
JOIN operacion.propietarios pr
ON p.nro_placa = pr.nro_placa
JOIN parametros.tipo_documentos td
ON pr.tipo_documento = td.nombre_tipo
WHERE p.estado = 'P'
AND p.soat_rtm
AND NOT p.propietario