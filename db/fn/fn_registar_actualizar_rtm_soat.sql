CREATE OR REPLACE FUNCTION operacion.fn_registar_actualizar_rtm_soat(
    p_nro_placa VARCHAR(20),
    p_numero_revision TEXT,
    p_tipo_documento_cda TEXT,
    p_numero_documento_cda TEXT,
    p_nombre_cda TEXT,
    p_fecha_expedicion_rmt DATE,
    p_fecha_vigencia_rtm DATE,
    p_numero_poliza TEXT,
    p_aseguradora TEXT,
    p_fecha_inicio_soat DATE,
    p_fecha_vencimiento_soat DATE,
    p_fecha_expedicion_soat DATE,
    p_tipo_documento VARCHAR(50),
    p_numero_documento VARCHAR(50),
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT id_vehiculo BIGINT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_id_propietario BIGINT;
    v_doc_actual TEXT;
    v_tipo_doc text;
BEGIN
    
    p_tipo_documento = UPPER(unaccent(TRIM(p_tipo_documento)));
    p_numero_documento = TRIM(p_numero_documento);

    -- --------------------------------------------------
    -- EL TIPO Y EL NUMERO DE DOCUMENTO SON OBLIGATORIOS
    -- --------------------------------------------------
    IF COALESCE(p_tipo_documento,'') = ''
        OR COALESCE(p_numero_documento,'') = '' THEN
        success := FALSE;
        msg := 'tipo documento y numero documento son obligatorios';
        RETURN;
    END IF;

    -- --------------------------------------------------
    -- VERIFICAMOS QUE TIPO DE DOCUMENTO EXISTA
    -- --------------------------------------------------
    
    SELECT nombre_tipo
    INTO v_tipo_doc
    FROM parametros.tipo_documentos
    WHERE nombre_tipo ILIKE '%' || REPLACE(p_tipo_documento, ' ', '%') || '%';
    

    IF v_tipo_doc IS NULL THEN
        success := FALSE;
        msg := 'tipo documento no existe en la Base de datos.';
        RETURN;
    END IF;

    -- --------------------------------------------------
    -- SI TODO VA BIEN CONTINUAMOS CON EL PROCESO
    -- --------------------------------------------------

    INSERT INTO operacion.vehiculos AS v (
        nro_placa,
        numero_revision,
        tipo_documento_cda,
        numero_documento_cda,
        nombre_cda,
        fecha_expedicion_rmt,
        fecha_vigencia_rtm,
        numero_poliza,
        aseguradora,
        fecha_inicio_soat,
        fecha_vencimiento_soat,
        fecha_expedicion_soat,
        fecha_actualizacion
    )
    VALUES (
        UPPER(TRIM(p_nro_placa)),
        p_numero_revision,
        p_tipo_documento_cda,
        p_numero_documento_cda,
        p_nombre_cda,
        p_fecha_expedicion_rmt,
        p_fecha_vigencia_rtm,
        p_numero_poliza,
        p_aseguradora,
        p_fecha_inicio_soat,
        p_fecha_vencimiento_soat,
        p_fecha_expedicion_soat,
        NOW()
    )
    ON CONFLICT (nro_placa)
    DO UPDATE SET
        numero_revision        = EXCLUDED.numero_revision,
        tipo_documento_cda     = EXCLUDED.tipo_documento_cda,
        numero_documento_cda   = EXCLUDED.numero_documento_cda,
        nombre_cda             = EXCLUDED.nombre_cda,
        fecha_expedicion_rmt   = EXCLUDED.fecha_expedicion_rmt,
        fecha_vigencia_rtm     = EXCLUDED.fecha_vigencia_rtm,
        numero_poliza          = EXCLUDED.numero_poliza,
        aseguradora            = EXCLUDED.aseguradora,
        fecha_inicio_soat      = EXCLUDED.fecha_inicio_soat,
        fecha_vencimiento_soat = EXCLUDED.fecha_vencimiento_soat,
        fecha_expedicion_soat  = EXCLUDED.fecha_expedicion_soat
    WHERE coalesce(v.fecha_vigencia_rtm,'1990-01-01'::date) < coalesce(EXCLUDED.fecha_vigencia_rtm,'1990-01-01'::date)
       OR coalesce(v.fecha_vencimiento_soat,'1990-01-01'::date) < coalesce(EXCLUDED.fecha_vencimiento_soat,'1990-01-01'::date)
    RETURNING v.id_vehiculo
    INTO id_vehiculo;

    success := TRUE;
    msg := 'Registro insertado/actualizado correctamente';

    -- -----------------------------------------------
    -- SI no hubo INSERT/UPDATE → buscar el id
    -- -----------------------------------------------
    IF id_vehiculo IS NULL THEN
        SELECT v.id_vehiculo
        INTO id_vehiculo
        FROM operacion.vehiculos v
        WHERE v.nro_placa = UPPER(TRIM(p_nro_placa));
        success := TRUE;
        msg := 'No se actualizo el RTM y/o el SOAT las fechas de vencimiento son menores o iguales a las ya registradas.';
    END IF;

    -- -----------------------------------------------
    -- LÓGICA PROPIETARIO
    -- -----------------------------------------------
    SELECT id_propietario, numero_documento
    INTO v_id_propietario, v_doc_actual
    FROM operacion.propietarios
    WHERE nro_placa = UPPER(TRIM(p_nro_placa))
    LIMIT 1;

    -- no existe → insertar
    IF v_id_propietario IS NULL THEN
        INSERT INTO operacion.propietarios (
            nro_placa,
            tipo_documento,
            numero_documento,
            fecha_registro
        )
        VALUES (
            UPPER(TRIM(p_nro_placa)),
            v_tipo_doc,
            p_numero_documento,
            NOW()
        );

    -- existe y documento distinto → actualizar
    ELSIF v_doc_actual IS DISTINCT FROM p_numero_documento THEN
        UPDATE operacion.propietarios
        SET
            tipo_documento   = v_tipo_doc,
            numero_documento = p_numero_documento,
            primer_nombre = '',
            segundo_nombre = '',
            primer_apellido = '',
            segundo_apellido = '',
            estado_persona = '',
            celular = '',
            correo_electronico = '',
            direccion = '',
            municipio = '',
            departamento = '',
            principal = '',
            telefono = '',
            fax = '',
            tipo_direccion = '',
            estado_direccion = '',
            direccion_migrada = ''
        WHERE id_propietario = v_id_propietario;
    END IF;

    -- --------------------------------------------------
    -- ACTUALIZAMOS EL ESTADO DE LA PLACA
    -- --------------------------------------------------
    PERFORM * FROM operacion.fn_marcar_proceso_placa(p_nro_placa,1);
    

EXCEPTION WHEN OTHERS THEN
     success := FALSE;
    
    -- Personalizamos para el constraint específico de la placa
    IF SQLSTATE = '23505' AND SQLERRM LIKE '%propietarios_nro_placa_key%' THEN
        msg := 'La placa ' || p_nro_placa || ' ya está en la tabla propietarios.';
        success := true;
    ELSE
        msg := SQLERRM;
    END IF;
    
    id_vehiculo := NULL;
END;
$$;