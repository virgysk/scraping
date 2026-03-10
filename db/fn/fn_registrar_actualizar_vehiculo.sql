CREATE OR REPLACE FUNCTION operacion.fn_registrar_actualizar_vehiculo(
    p_nro_placa VARCHAR(20),
    p_clase_vehiculo TEXT,
    p_marca_vehiculo TEXT,
    p_linea_vehiculo TEXT,
    p_carroceria TEXT,
    p_color TEXT,
    p_modelo TEXT,
    p_cilindraje TEXT,
    p_capacidad_carga TEXT,
    p_numero_motor TEXT,
    p_numero_serie TEXT,
    p_numero_chasis TEXT,
    p_vin TEXT,
    p_origen_registro TEXT,
    p_registro TEXT,
    p_servicio TEXT,
    p_capacidad_pasajeros TEXT,
    p_peso_bruto_vehicular_kg TEXT,
    p_capacidad_carga_ton TEXT,
    p_numero_aceptacion TEXT,
    p_numero_levante TEXT,
    p_vehiculo_inscrito_runt TEXT,
    p_realizo_auto_declaracion TEXT,
    p_auto_declaracion_aprobada_ot TEXT,
    p_posee_gravamenes TEXT,
    p_soat_vigente TEXT,
    p_rtm_vigente TEXT,
    p_tipo_revision TEXT,
    p_certificaciones_vigentes TEXT,
    p_estado_registro_vehiculo TEXT,
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT id_vehiculo BIGINT
)
LANGUAGE plpgsql
AS
$$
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
$$;