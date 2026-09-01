SELECT  igv.*,p.registro_previo
FROM operacion.informacion_general_view igv
JOIN operacion.placas p
ON p.nro_placa = igv.nro_placa
JOIN operacion.lotes l
ON l.id_lote = p.id_lote_fk
WHERE igv.nro_placa = 'UWR811'
  AND l.id_cliente_fk = 12345
  AND l.id_estado_lote_fk != 4  -- DESCARTADO
  and l.incluir_runt = false --ESTE ES EL PARAMETRO QUE DEBE MANADR EAGLE PARA SABER QUE TIPO ES EL QUE QUIERE: U o A
  AND p.estado = 'C'
  AND p.fecha_consulta >= current_date - '5 days'::interval