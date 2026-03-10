CREATE OR REPLACE FUNCTION operacion.fn_registar_placas_lote(
    p_nro_placa  VARCHAR(20),
    p_id_lote    BIGINT,
    OUT success  BOOLEAN,
    OUT msg      TEXT,
    OUT id_placa BIGINT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_total_registros BIGINT;
    v_actuales   BIGINT;
BEGIN
    success := FALSE;
    id_placa := NULL;

    p_nro_placa := UPPER(TRIM(p_nro_placa));

    -- =========================
    -- Validar placa
    -- =========================
    IF p_nro_placa IS NULL OR p_nro_placa = '' THEN
        msg := 'Placa obligatoria';
        RETURN;
    END IF;

    -- =========================
    -- Bloquear lote (concurrencia segura)
    -- =========================
    SELECT total_registros
    INTO v_total_registros
    FROM operacion.lotes
    WHERE id_lote = p_id_lote
    FOR UPDATE;

    IF NOT FOUND THEN
        msg := 'Lote no existe';
        RETURN;
    END IF;

    -- =========================
    -- Contar placas actuales
    -- =========================
    SELECT COUNT(*)
    INTO v_actuales
    FROM operacion.placas
    WHERE id_lote_fk = p_id_lote;

    IF v_actuales >= v_total_registros THEN
        msg := 'El lote ya alcanzó el máximo de placas permitidas';
        RETURN;
    END IF;

    -- =========================
    -- Insertar
    -- =========================
    BEGIN
        INSERT INTO operacion.placas as p(
            nro_placa,
            id_lote_fk
        )
        VALUES (
            p_nro_placa,
            p_id_lote
        )
        RETURNING p.id_placa
        INTO id_placa;
    EXCEPTION WHEN unique_violation THEN
        msg := 'La placa ya está registrada en este lote';
        RETURN;
    END;

    success := TRUE;
    msg := 'Placa registrada correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;