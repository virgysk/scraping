-- FUNCTION: operacion.fn_registrar_actualizar_vehiculo(character varying, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text)

-- DROP FUNCTION IF EXISTS operacion.fn_registrar_actualizar_vehiculo(character varying, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text);

CREATE OR REPLACE FUNCTION operacion.fn_registrar_actualizar_vehiculo(
    p_nro_placa character varying,
    p_clase_vehiculo text,
    p_marca_vehiculo text,
    p_linea_vehiculo text,
    p_carroceria text,
    p_color text,
    p_modelo text,
    p_cilindraje text,
    p_capacidad_carga text,
    p_numero_motor text,
    p_numero_serie text,
    p_numero_chasis text,
    p_vin text,
    p_origen_registro text,
    p_registro text,
    p_servicio text,
    p_capacidad_pasajeros text,
    p_peso_bruto_vehicular_kg text,
    p_capacidad_carga_ton text,
    p_numero_aceptacion text,
    p_numero_levante text,
    p_vehiculo_inscrito_runt text,
    p_realizo_auto_declaracion text,
    p_auto_declaracion_aprobada_ot text,
    p_posee_gravamenes text,
    p_soat_vigente text,
    p_rtm_vigente text,
    p_tipo_revision text,
    p_certificaciones_vigentes text,
    p_estado_registro_vehiculo text,
    OUT success boolean,
    OUT msg text,
    OUT id_vehiculo bigint)
    RETURNS record
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$
BEGIN
    INSERT INTO operacion.vehiculos AS v (
        nro_placa,
        clase_vehiculo,
        marca_vehiculo,
        linea_vehiculo,
        carroceria,
        color,
        modelo,
        cilindraje,
        capacidad_carga,
        numero_motor,
        numero_serie,
        numero_chasis,
        vin,
        origen_registro,
        registro,
        servicio,
        capacidad_pasajeros,
        peso_bruto_vehicular_kg,
        capacidad_carga_ton,
        numero_aceptacion,
        numero_levante,
        vehiculo_inscrito_runt,
        realizo_auto_declaracion,
        auto_declaracion_aprobada_ot,
        posee_gravamenes,
        soat_vigente,
        rtm_vigente,
        tipo_revision,
        certificaciones_vigentes,
        estado_registro_vehiculo,
        fecha_actualizacion
    )
    VALUES (
        UPPER(TRIM(p_nro_placa)),
        p_clase_vehiculo,
        p_marca_vehiculo,
        p_linea_vehiculo,
        p_carroceria,
        p_color,
        p_modelo,
        p_cilindraje,
        p_capacidad_carga,
        p_numero_motor,
        p_numero_serie,
        p_numero_chasis,
        p_vin,
        p_origen_registro,
        p_registro,
        p_servicio,
        p_capacidad_pasajeros,
        p_peso_bruto_vehicular_kg,
        p_capacidad_carga_ton,
        p_numero_aceptacion,
        p_numero_levante,
        p_vehiculo_inscrito_runt,
        p_realizo_auto_declaracion,
        p_auto_declaracion_aprobada_ot,
        p_posee_gravamenes,
        p_soat_vigente,
        p_rtm_vigente,
        p_tipo_revision,
        p_certificaciones_vigentes,
        p_estado_registro_vehiculo,
        NOW()
    )
    ON CONFLICT (nro_placa)
    DO UPDATE SET
        clase_vehiculo                = EXCLUDED.clase_vehiculo,
        marca_vehiculo                = EXCLUDED.marca_vehiculo,
        linea_vehiculo                = EXCLUDED.linea_vehiculo,
        carroceria                    = EXCLUDED.carroceria,
        color                         = EXCLUDED.color,
        modelo                        = EXCLUDED.modelo,
        cilindraje                    = EXCLUDED.cilindraje,
        capacidad_carga               = EXCLUDED.capacidad_carga,
        numero_motor                  = EXCLUDED.numero_motor,
        numero_serie                  = EXCLUDED.numero_serie,
        numero_chasis                 = EXCLUDED.numero_chasis,
        vin                           = EXCLUDED.vin,
        origen_registro               = EXCLUDED.origen_registro,
        registro                      = EXCLUDED.registro,
        servicio                      = EXCLUDED.servicio,
        capacidad_pasajeros           = EXCLUDED.capacidad_pasajeros,
        peso_bruto_vehicular_kg       = EXCLUDED.peso_bruto_vehicular_kg,
        capacidad_carga_ton           = EXCLUDED.capacidad_carga_ton,
        numero_aceptacion             = EXCLUDED.numero_aceptacion,
        numero_levante                = EXCLUDED.numero_levante,
        vehiculo_inscrito_runt        = EXCLUDED.vehiculo_inscrito_runt,
        realizo_auto_declaracion      = EXCLUDED.realizo_auto_declaracion,
        auto_declaracion_aprobada_ot  = EXCLUDED.auto_declaracion_aprobada_ot,
        posee_gravamenes              = EXCLUDED.posee_gravamenes,
        soat_vigente                  = EXCLUDED.soat_vigente,
        rtm_vigente                   = EXCLUDED.rtm_vigente,
        tipo_revision                 = EXCLUDED.tipo_revision,
        certificaciones_vigentes      = EXCLUDED.certificaciones_vigentes,
        estado_registro_vehiculo      = EXCLUDED.estado_registro_vehiculo
    RETURNING v.id_vehiculo
    INTO id_vehiculo;

    -- --------------------------------------------------
    -- ACTUALIZAMOS EL ESTADO DE LA PLACA
    -- --------------------------------------------------
    PERFORM * FROM operacion.fn_marcar_proceso_placa(p_nro_placa,2);

    -- --------------------------------------------------
    -- RESPONDEMOS
    -- --------------------------------------------------
    success := TRUE;
    msg := 'Vehículo registrado/actualizado correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    id_vehiculo := NULL;
END;
$BODY$;