-- DROP FUNCTION IF EXISTS operacion.fn_registar_lote(bigint, bigint, bigint);
-- DROP FUNCTION IF EXISTS operacion.fn_registar_lote(bigint, bigint);

CREATE OR REPLACE FUNCTION operacion.fn_registar_lote(
    p_id_cliente     BIGINT,
    p_cant_registros BIGINT,
    p_id_usuario     BIGINT DEFAULT NULL::bigint,
    p_incluir_runt   BOOLEAN DEFAULT FALSE,
    OUT success      BOOLEAN,
    OUT msg          TEXT,
    OUT id_lote      BIGINT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_id_lote BIGINT;
    v_existe  BOOLEAN;
BEGIN
    -- =========================
    -- Validaciones
    -- =========================

    IF p_id_cliente IS NULL THEN
        success := FALSE;
        msg := 'id_cliente es obligatorio';
        RETURN;
    END IF;

    IF p_cant_registros IS NULL OR p_cant_registros <= 0 THEN
        success := FALSE;
        msg := 'pendientes debe ser mayor a 0';
        RETURN;
    END IF;

    -- =========================
    -- Validar que el cliente exista
    -- =========================

    SELECT EXISTS (
        SELECT 1
        FROM suscripcion.clientes
        WHERE id_cliente = p_id_cliente
          AND estado = TRUE
    )
    INTO v_existe;

    IF NOT v_existe THEN
        success := FALSE;
        msg := 'El cliente no existe o está inactivo';
        RETURN;
    END IF;

    -- =========================
    -- Crear lote
    -- =========================

    v_id_lote := nextval('operacion.seq_lotes');

    INSERT INTO operacion.lotes (
        id_lote,
        id_cliente_fk,
        id_estado_lote_fk,
        total_registros,
        registros_procesados,
        id_usuario_fk,
        incluir_runt
    )
    VALUES (
        v_id_lote,
        p_id_cliente,
        1, -- estado inicial
        p_cant_registros,
        0,
        p_id_usuario,
        p_incluir_runt
    );

    id_lote := v_id_lote;
    success := TRUE;
    msg := 'Lote registrado correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    id_lote := NULL;
END;
$$;