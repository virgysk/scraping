CREATE OR REPLACE FUNCTION autenticacion.fn_registrar_actualizar_usuario(
    p_id_usuario BIGINT,
    p_nombres VARCHAR,
    p_apellidos VARCHAR,
    p_username VARCHAR,
    p_contrasena TEXT,
    p_correo VARCHAR,
    p_id_perfil_fk INTEGER,
    OUT success BOOLEAN,
    OUT msg TEXT
)
LANGUAGE plpgsql
AS
$$
BEGIN

    p_nombres := UPPER(TRIM(p_nombres));
    p_apellidos := UPPER(TRIM(p_apellidos));
    p_username := TRIM(p_username);
    p_correo := LOWER(TRIM(p_correo));

    -- ----------------------------------------------
    -- VALIDACIONES GENERALES (NO NULL / NO VACÍO)
    -- ----------------------------------------------
    IF p_id_usuario IS NULL THEN
        success := FALSE;
        msg := 'El id_usuario es obligatorio';
        RETURN;
    END IF;

    IF p_nombres IS NULL OR p_nombres = '' THEN
        success := FALSE;
        msg := 'El nombre es obligatorio';
        RETURN;
    END IF;

    IF p_apellidos IS NULL OR p_apellidos = '' THEN
        success := FALSE;
        msg := 'El apellido es obligatorio';
        RETURN;
    END IF;

    IF p_username IS NULL OR p_username = '' THEN
        success := FALSE;
        msg := 'El username es obligatorio';
        RETURN;
    END IF;

    IF p_correo IS NULL OR p_correo = '' THEN
        success := FALSE;
        msg := 'El correo es obligatorio';
        RETURN;
    END IF;

    IF p_id_perfil_fk IS NULL THEN
        success := FALSE;
        msg := 'El perfil es obligatorio';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- VALIDAR PERFIL
    -- ----------------------------------------------
    IF NOT EXISTS (
        SELECT 1
        FROM autenticacion.perfiles p
        WHERE p.id_perfil = p_id_perfil_fk
    ) THEN
        success := FALSE;
        msg := 'El perfil no existe';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- INSERT
    -- ----------------------------------------------
    IF NOT EXISTS (
        SELECT 1
        FROM autenticacion.usuarios u
        WHERE u.id_usuario = p_id_usuario
    ) THEN

        -- VALIDAR CONTRASEÑA SOLO EN INSERT
        IF p_contrasena IS NULL OR TRIM(p_contrasena) = '' THEN
            success := FALSE;
            msg := 'La contraseña es obligatoria para nuevos usuarios';
            RETURN;
        END IF;

        INSERT INTO autenticacion.usuarios(
            id_usuario,
            nombres,
            apellidos,
            username,
            contrasena,
            correo,
            id_perfil_fk,
            fecha_registro
        )
        VALUES(
            p_id_usuario,
            p_nombres,
            p_apellidos,
            p_username,
            crypt(p_contrasena, gen_salt('bf', 10)),
            p_correo,
            p_id_perfil_fk,
            NOW()
        );

        success := TRUE;
        msg := 'Usuario registrado correctamente';
        RETURN;

    END IF;

    -- ----------------------------------------------
    -- UPDATE (SIN CONTRASEÑA)
    -- ----------------------------------------------
    UPDATE autenticacion.usuarios u
    SET
        nombres = p_nombres,
        apellidos = p_apellidos,
        username = p_username,
        correo = p_correo,
        id_perfil_fk = p_id_perfil_fk
    WHERE u.id_usuario = p_id_usuario;

    success := TRUE;
    msg := 'Usuario actualizado correctamente';

EXCEPTION
WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;