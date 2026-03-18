CREATE OR REPLACE FUNCTION autenticacion.fn_actualizar_contrasena(
    p_id_usuario BIGINT,
    p_contrasena_actual TEXT,
    p_nueva_contrasena TEXT,
    OUT success BOOLEAN,
    OUT msg TEXT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_password_db TEXT;
BEGIN

    p_contrasena_actual := TRIM(p_contrasena_actual);
    p_nueva_contrasena := TRIM(p_nueva_contrasena);

    -- ----------------------------------------------
    -- VALIDAR ID USUARIO
    -- ----------------------------------------------
    IF p_id_usuario IS NULL THEN
        success := FALSE;
        msg := 'El id_usuario es obligatorio';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- OBTENER PASSWORD ACTUAL
    -- ----------------------------------------------
    SELECT u.contrasena
    INTO v_password_db
    FROM autenticacion.usuarios u
    WHERE u.id_usuario = p_id_usuario;

    IF v_password_db IS NULL THEN
        success := FALSE;
        msg := 'El usuario no existe';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- VALIDAR CONTRASEÑA ACTUAL
    -- ----------------------------------------------
    IF p_contrasena_actual IS NULL OR p_contrasena_actual = '' THEN
        success := FALSE;
        msg := 'Debe ingresar la contraseña actual';
        RETURN;
    END IF;

    IF v_password_db <> crypt(p_contrasena_actual, v_password_db) THEN
        success := FALSE;
        msg := 'La contraseña actual no es correcta';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- VALIDAR NUEVA CONTRASEÑA
    -- ----------------------------------------------
    IF p_nueva_contrasena IS NULL OR p_nueva_contrasena = '' THEN
        success := FALSE;
        msg := 'La nueva contraseña es obligatoria';
        RETURN;
    END IF;

    -- 🚨 Nueva no puede ser igual a la anterior
    IF v_password_db = crypt(p_nueva_contrasena, v_password_db) THEN
        success := FALSE;
        msg := 'La nueva contraseña no puede ser igual a la actual';
        RETURN;
    END IF;

    -- ----------------------------------------------
    -- ACTUALIZAR CONTRASEÑA
    -- ----------------------------------------------
    UPDATE autenticacion.usuarios
    SET contrasena = crypt(p_nueva_contrasena, gen_salt('bf', 10))
    WHERE id_usuario = p_id_usuario;

    success := TRUE;
    msg := 'Contraseña actualizada correctamente';

EXCEPTION
WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;