-- View: operacion.informacion_general_view

-- DROP VIEW operacion.informacion_general_view;

CREATE OR REPLACE VIEW operacion.informacion_general_view
 AS
 SELECT v.nro_placa,
    v.estado_registro_vehiculo,
    v.marca_vehiculo,
    COALESCE(m.id_marca, 0) AS id_marca,
    v.linea_vehiculo,
    COALESCE(l.id_codigows_linea, 0) AS id_linea_ws,
    v.clase_vehiculo,
    COALESCE(tv.id_tipo_vehiculo, 43) AS id_clase_vehiculo,
    v.carroceria,
    COALESCE(tc.id_tipo_carroceria, 0) AS id_carroceria,
    upper(v.servicio) AS tipo_servicio,
    ts.id_tipo_servicio,
    v.color,
    COALESCE(c.id_color, 0) AS id_color,
    v.modelo,
    TRIM(BOTH FROM v.org_matricula)::character varying(100) AS org_matricula,
    COALESCE(o.id_organismo, 0::bigint) AS divipo_org,
    v.fecha_matricula,
    v.soat_vigente,
    v.fecha_inicio_soat,
    v.fecha_expedicion_soat,
    v.fecha_vencimiento_soat,
    v.numero_poliza,
    v.aseguradora,
    v.rtm_vigente,
    v.fecha_expedicion_rmt AS fecha_expedicion_rtm,
    v.fecha_vigencia_rtm,
    v.numero_revision,
    v.tipo_documento_cda,
    v.numero_documento_cda,
    v.nombre_cda,
    v.cilindraje,
    v.numero_motor,
    v.numero_serie,
    v.numero_chasis,
    v.vin,
    p.tipo_documento AS tipo_documento_pro,
    td.id_tipo_doc AS id_tipo_documento_pro,
    td.abreviatura AS abreviatura_documento_pro,
    p.numero_documento AS numero_documento_pro,
    p.primer_nombre,
    p.segundo_nombre,
    p.primer_apellido,
    p.segundo_apellido,
    p.estado_persona,
    p.celular,
    p.telefono,
    p.correo_electronico,
    p.direccion,
    p.municipio,
    p.departamento,
    COALESCE(mdv.divipo, 99999999::bigint) AS divipo,
    p.principal AS direccion_principal,
    p.tipo_direccion,
    p.estado_direccion,
    p.direccion_migrada,
    v.consulta_matricula
   FROM operacion.vehiculos v
     JOIN parametros.tipo_servicios ts ON upper(v.servicio) = upper(ts.tipo_ser_desc::text)
     JOIN operacion.propietarios p ON v.nro_placa::text = p.nro_placa::text
     JOIN parametros.tipo_documentos td ON upper(p.tipo_documento::text) = upper(td.nombre_tipo::text)
     LEFT JOIN parametros.marcas m ON m.marca_desc = v.marca_vehiculo
     LEFT JOIN parametros.linea l ON l.tipo_linea_desc = v.linea_vehiculo AND l.id_codigomarca_linea = m.id_marca
     LEFT JOIN parametros.tipo_vehiculos tv ON tv.tipo_veh_desc::text = v.clase_vehiculo
     LEFT JOIN parametros.tipo_carroceria tc ON tc.tipo_carroceria_desc = v.carroceria
     LEFT JOIN parametros.color c ON c.color_desc = v.color
     LEFT JOIN parametros.organismos o ON TRIM(BOTH FROM o.nombre::text) = TRIM(BOTH FROM v.org_matricula::text)
     LEFT JOIN parametros.municipios_departamentos_view mdv
     ON mdv.nombre_municipio::text = p.municipio::text AND mdv.nombre_departamento::text = p.departamento::text;