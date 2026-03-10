CREATE OR REPLACE FUNCTION operacion.fn_registar_actualizar_propietario(
    p_nro_placa VARCHAR(20),
    p_tipo_documento VARCHAR(50),
    p_numero_documento VARCHAR(50),
    p_primer_nombre VARCHAR(100),
    p_segundo_nombre VARCHAR(100),
    p_primer_apellido VARCHAR(100),
    p_segundo_apellido VARCHAR(100),
    p_estado_persona VARCHAR(20),
    p_celular VARCHAR(100),
    p_correo_electronico VARCHAR(500),
    p_direccion VARCHAR(500),
    p_municipio VARCHAR(200),
    p_departamento VARCHAR(200),
    p_principal VARCHAR(10),
    p_telefono VARCHAR(100),
    p_fax VARCHAR(100),
    p_tipo_direccion VARCHAR(50),
    p_estado_direccion VARCHAR(20),
    p_direccion_migrada VARCHAR(20),
    p_fecha_registro_runt DATE,
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT id_propietario BIGINT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_tipo_doc text;
BEGIN

    p_tipo_documento = UPPER(unaccent(TRIM(p_tipo_documento)));
    p_numero_documento = TRIM(p_numero_documento);
    p_primer_nombre = UPPER(p_primer_nombre);
    p_nro_placa = UPPER(TRIM(p_nro_placa));

    -- --------------------------------------------------
    -- CAMPOS MINIMOS OBLIGATORIOS
    -- --------------------------------------------------
    IF COALESCE(p_tipo_documento,'') = ''
        OR COALESCE(p_numero_documento,'') = ''
        OR COALESCE(p_primer_nombre,'') = '' THEN
        success := FALSE;
        msg := 'tipo documento,número documento y el nombre son obligatorios';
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

    p_tipo_documento = v_tipo_doc;


    INSERT INTO operacion.propietarios AS pr (
        nro_placa,
        tipo_documento,
        numero_documento,
        primer_nombre,
        segundo_nombre,
        primer_apellido,
        segundo_apellido,
        estado_persona,
        celular,
        correo_electronico,
        direccion,
        municipio,
        departamento,
        principal,
        telefono,
        fax,
        tipo_direccion,
        estado_direccion,
        direccion_migrada,
        fecha_registro_runt,
        fecha_actualizacion
    )
    VALUES (
        p_nro_placa,
        p_tipo_documento,
        p_numero_documento,
        p_primer_nombre,
        p_segundo_nombre,
        p_primer_apellido,
        p_segundo_apellido,
        p_estado_persona,
        p_celular,
        p_correo_electronico,
        p_direccion,
        p_municipio,
        p_departamento,
        p_principal,
        p_telefono,
        p_fax,
        p_tipo_direccion,
        p_estado_direccion,
        p_direccion_migrada,
        p_fecha_registro_runt,
        NOW()
    )
    ON CONFLICT (nro_placa)
    DO UPDATE
    SET
        tipo_documento      = EXCLUDED.tipo_documento,
        numero_documento    = EXCLUDED.numero_documento,
        primer_nombre       = EXCLUDED.primer_nombre,
        segundo_nombre      = EXCLUDED.segundo_nombre,
        primer_apellido     = EXCLUDED.primer_apellido,
        segundo_apellido    = EXCLUDED.segundo_apellido,
        estado_persona      = EXCLUDED.estado_persona,
        celular             = EXCLUDED.celular,
        correo_electronico  = EXCLUDED.correo_electronico,
        direccion           = EXCLUDED.direccion,
        municipio           = EXCLUDED.municipio,
        departamento        = EXCLUDED.departamento,
        principal           = EXCLUDED.principal,
        telefono            = EXCLUDED.telefono,
        fax                 = EXCLUDED.fax,
        tipo_direccion      = EXCLUDED.tipo_direccion,
        estado_direccion    = EXCLUDED.estado_direccion,
        direccion_migrada   = EXCLUDED.direccion_migrada,
        fecha_registro_runt = EXCLUDED.fecha_registro_runt    
    RETURNING pr.id_propietario
    INTO id_propietario;

    -- --------------------------------------------------
    -- ACTUALIZAMOS EL ESTADO DE LA PLACA
    -- --------------------------------------------------
    PERFORM * FROM operacion.fn_marcar_proceso_placa(p_nro_placa,3);

    -- --------------------------------------------------
    -- RESPONDEMOS
    -- --------------------------------------------------
    success := TRUE;
    msg := 'Propietario registrado/actualizado correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    id_propietario := NULL;
END;
$$;