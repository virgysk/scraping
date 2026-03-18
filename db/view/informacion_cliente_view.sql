CREATE OR REPLACE VIEW suscripcion.informacion_cliente_view AS
SELECT 
    cl.id_cliente,
    cl.razon_social,
    cl.id_tipo_doc_fk,
    td.nombre_tipo AS tipo_documento,
    td.abreviatura AS tipo_doc_abreviatura,
    cl.direccion,
    cl.id_municipio_fk,
    mdv.nombre_municipio,
    mdv.nombre_departamento,
    mdv.municipio_departamento,
    cl.correo,
    cl.telefono,
    cl.id_combo_fk,
    cb.descripcion AS tipo_suscripcion,
    cl.estado,
    cl.bearer,
    cl.fecha_bearer,
    cl.fecha_registro
FROM suscripcion.clientes cl
JOIN parametros.municipios_departamentos_view mdv
    ON cl.id_municipio_fk = mdv.id_municipio
JOIN parametros.tipo_documentos td
    ON cl.id_tipo_doc_fk = td.id_tipo_doc
JOIN suscripcion.combos cb
    ON cl.id_combo_fk = cb.id_combo;