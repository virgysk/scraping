CREATE OR REPLACE FUNCTION autenticacion.fn_registrar_actualizar_perfil(
    p_id_perfil INTEGER,
    p_nombre VARCHAR,
    p_descripcion VARCHAR,
    p_estado BOOLEAN,
    p_modulos INTEGER[],
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT out_id_perfil INTEGER
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_id_perfil INTEGER;
BEGIN

    -- ----------------------------------------------
    -- VALIDAR MODULOS EXISTENTES
    -- ----------------------------------------------
    IF EXISTS (
        SELECT 1
        FROM unnest(p_modulos) m
        LEFT JOIN autenticacion.modulos mo
            ON mo.id_modulo = m
        WHERE mo.id_modulo IS NULL
    ) THEN
        success := FALSE;
        msg := 'Uno o más módulos no existen';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- INSERTAR PERFIL
    -- ----------------------------------------------
    IF p_id_perfil IS NULL THEN
        
        INSERT INTO autenticacion.perfiles(
            nombre,
            descripcion,
            estado,
            fecha_registro
        )
        VALUES(
            p_nombre,
            p_descripcion,
            p_estado,
            NOW()
        )
        RETURNING id_perfil INTO v_id_perfil;

    -- ----------------------------------------------
    -- ACTUALIZAR PERFIL
    -- ----------------------------------------------
    ELSE

        IF NOT EXISTS (
            SELECT 1
            FROM autenticacion.perfiles p
            WHERE p.id_perfil = p_id_perfil
        ) THEN
            success := FALSE;
            msg := 'El perfil no existe';
            RETURN;
        END IF;

        UPDATE autenticacion.perfiles p
        SET
            nombre = p_nombre,
            descripcion = p_descripcion,
            estado = p_estado
        WHERE p.id_perfil = p_id_perfil;

        v_id_perfil := p_id_perfil;

    END IF;

    -- ----------------------------------------------
    -- ELIMINAR MODULOS QUE YA NO ESTÁN
    -- ----------------------------------------------
    DELETE FROM autenticacion.perfiles_modulos pm
    WHERE pm.id_perfil_fk = v_id_perfil
    AND (
        p_modulos IS NULL
        OR pm.id_modulo_fk <> ALL(p_modulos)
    );

    -- ----------------------------------------------
    -- INSERTAR NUEVOS MODULOS
    -- ----------------------------------------------
    INSERT INTO autenticacion.perfiles_modulos(
        id_perfil_fk,
        id_modulo_fk,
        fecha_registro
    )
    SELECT
        v_id_perfil,
        m,
        NOW()
    FROM unnest(p_modulos) m
    WHERE NOT EXISTS (
        SELECT 1
        FROM autenticacion.perfiles_modulos pm
        WHERE pm.id_perfil_fk = v_id_perfil
        AND pm.id_modulo_fk = m
    );

    -- ----------------------------------------------
    success := TRUE;
    msg := 'Perfil registrado o actualizado correctamente';
    out_id_perfil := v_id_perfil;

EXCEPTION
WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;