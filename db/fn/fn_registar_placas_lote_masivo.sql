CREATE OR REPLACE FUNCTION operacion.fn_registar_placas_lote_masivo(
    p_id_lote      BIGINT,
    p_placas       TEXT[],
    OUT success    BOOLEAN,
    OUT msg        TEXT,
    OUT insertadas INTEGER
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_total_registros BIGINT;
    v_actuales   BIGINT;
    v_nuevas     INTEGER;
BEGIN
    success := FALSE;
    insertadas := 0;

    IF p_placas IS NULL OR array_length(p_placas,1) IS NULL THEN
        msg := 'Lista de placas vacía';
        RETURN;
    END IF;

    -- bloquear lote
    SELECT total_registros
    INTO v_total_registros
    FROM operacion.lotes
    WHERE id_lote = p_id_lote
    FOR UPDATE;

    IF NOT FOUND THEN
        msg := 'Lote no existe';
        RETURN;
    END IF;

    -- actuales
    SELECT COUNT(*)
    INTO v_actuales
    FROM operacion.placas
    WHERE id_lote_fk = p_id_lote;

    v_nuevas := array_length(p_placas,1);

    -- validar límite
    IF (v_actuales + v_nuevas) > v_total_registros THEN
        msg := format(
            'Supera la cantidad de placas esperadas: actuales=%s nuevas=%s máximo=%s',
            v_actuales, v_nuevas, v_total_registros
        );
        RETURN;
    END IF;

    -- INSERT MASIVO
    INSERT INTO operacion.placas (
        nro_placa,
        id_lote_fk,
        fecha_registro
    )
    SELECT DISTINCT
        UPPER(TRIM(p)),
        p_id_lote,
        NOW()
    FROM unnest(p_placas) AS p
    WHERE TRIM(p) <> ''
    ON CONFLICT (id_lote_fk, nro_placa) DO NOTHING;

    GET DIAGNOSTICS insertadas = ROW_COUNT;

    success := TRUE;
    msg := format('%s placas registradas correctamente', insertadas);

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;