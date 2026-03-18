CREATE OR REPLACE FUNCTION suscripcion.fn_registrar_actualizar_cliente(
    p_id_cliente BIGINT,
    p_razon_social VARCHAR,
    p_id_tipo_doc_fk BIGINT,
    p_direccion VARCHAR,
    p_id_municipio_fk BIGINT,
    p_correo VARCHAR,
    p_telefono VARCHAR,
    p_id_combo_fk BIGINT,
    p_estado BOOLEAN,
    OUT success BOOLEAN,
    OUT msg TEXT
)
LANGUAGE plpgsql
AS
$$
BEGIN

    -- ----------------------------------------------
    -- VALIDACIONES CAMPOS OBLIGATORIOS
    -- ----------------------------------------------
    IF p_id_cliente IS NULL THEN
        success := FALSE;
        msg := 'El id_cliente es obligatorio';
        RETURN;
    END IF;

    IF p_razon_social IS NULL OR TRIM(p_razon_social) = '' THEN
        success := FALSE;
        msg := 'La razón social es obligatoria';
        RETURN;
    END IF;

    IF p_direccion IS NULL OR TRIM(p_direccion) = '' THEN
        success := FALSE;
        msg := 'La dirección es obligatoria';
        RETURN;
    END IF;

    IF p_correo IS NULL OR TRIM(p_correo) = '' THEN
        success := FALSE;
        msg := 'El correo es obligatorio';
        RETURN;
    END IF;

    IF p_telefono IS NULL OR TRIM(p_telefono) = '' THEN
        success := FALSE;
        msg := 'El teléfono es obligatorio';
        RETURN;
    END IF;

    IF p_id_combo_fk IS NULL THEN
        success := FALSE;
        msg := 'El combo es obligatorio';
        RETURN;
    END IF;

    IF p_estado IS NULL THEN
        success := FALSE;
        msg := 'El estado es obligatorio';
        RETURN;
    END IF;

    IF p_id_municipio_fk IS NULL THEN
        success := FALSE;
        msg := 'El municipio es obligatorio';
        RETURN;
    END IF;

    IF p_id_tipo_doc_fk IS NULL THEN
        success := FALSE;
        msg := 'El tipo de documento es obligatorio';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- VALIDAR EXISTENCIA DE RELACIONES
    -- ----------------------------------------------
    IF NOT EXISTS (
        SELECT 1 FROM suscripcion.combos c
        WHERE c.id_combo = p_id_combo_fk
    ) THEN
        success := FALSE;
        msg := 'El combo no existe';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM parametros.municipios m
        WHERE m.id_municipio = p_id_municipio_fk
    ) THEN
        success := FALSE;
        msg := 'El municipio no existe';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM parametros.tipo_documentos td
        WHERE td.id_tipo_doc = p_id_tipo_doc_fk
    ) THEN
        success := FALSE;
        msg := 'El tipo de documento no existe';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- VALIDAR CORREO DUPLICADO
    -- ----------------------------------------------
    IF EXISTS (
        SELECT 1
        FROM suscripcion.clientes c
        WHERE LOWER(TRIM(c.correo)) = LOWER(TRIM(p_correo))
          AND c.id_cliente <> p_id_cliente
    ) THEN
        success := FALSE;
        msg := 'Ya existe un cliente con ese correo';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- UPSERT
    -- ----------------------------------------------
    INSERT INTO suscripcion.clientes AS c (
        id_cliente,
        razon_social,
        direccion,
        correo,
        telefono,
        id_combo_fk,
        estado,
        id_municipio_fk,
        id_tipo_doc_fk
    )
    VALUES (
        p_id_cliente,
        UPPER(TRIM(p_razon_social)),
        UPPER(TRIM(p_direccion)),
        LOWER(TRIM(p_correo)),
        TRIM(p_telefono),
        p_id_combo_fk,
        p_estado,
        p_id_municipio_fk,
        p_id_tipo_doc_fk
    )
    ON CONFLICT (id_cliente)
    DO UPDATE SET
        razon_social     = EXCLUDED.razon_social,
        direccion        = EXCLUDED.direccion,
        correo           = EXCLUDED.correo,
        telefono         = EXCLUDED.telefono,
        id_combo_fk      = EXCLUDED.id_combo_fk,
        estado           = EXCLUDED.estado,
        id_municipio_fk  = EXCLUDED.id_municipio_fk,
        id_tipo_doc_fk   = EXCLUDED.id_tipo_doc_fk;

    -- ----------------------------------------------
    -- RESPUESTA
    -- ----------------------------------------------
    success := TRUE;
    msg := 'Cliente registrado/actualizado correctamente';

EXCEPTION
WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;