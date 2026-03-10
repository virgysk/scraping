CREATE OR REPLACE FUNCTION operacion.fn_marcar_proceso_placa(
    p_nro_placa VARCHAR(20),
    p_proceso   INTEGER,
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT lotes_afectados INTEGER
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_ids_lotes BIGINT[];
BEGIN
    lotes_afectados := 0;

    -- ---------------------------------------------------------------
    -- validar proceso
    -- ---------------------------------------------------------------
    IF p_proceso NOT IN (1,2,3) THEN
        success := FALSE;
        msg := 'Proceso inválido';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 1) actualizar flag SOLO si cambia
    -- ---------------------------------------------------------------
    UPDATE operacion.placas
    SET
        soat_rtm    = CASE WHEN p_proceso = 1 THEN TRUE ELSE soat_rtm END,
        automotor   = CASE WHEN p_proceso = 2 THEN TRUE ELSE automotor END,
        propietario = CASE WHEN p_proceso = 3 THEN TRUE ELSE propietario END,
        fecha_consulta = NOW()
    WHERE nro_placa = UPPER(TRIM(p_nro_placa))
      AND (
            (p_proceso = 1 AND NOT soat_rtm) OR
            (p_proceso = 2 AND NOT automotor) OR
            (p_proceso = 3 AND NOT propietario)
          );

    -- ---------------------------------------------------------------
    -- 2) marcar COMPLETAS (ahora sí ve los TRUE)
    --    guardamos lotes afectados
    -- ---------------------------------------------------------------
    WITH completas AS (
        UPDATE operacion.placas
        SET estado = 'C'
        WHERE nro_placa = UPPER(TRIM(p_nro_placa))
          AND estado <> 'C'
          AND soat_rtm
          AND automotor
          AND propietario
        RETURNING id_lote_fk
    )
    SELECT array_agg(id_lote_fk)
    INTO v_ids_lotes
    FROM completas;

    IF v_ids_lotes IS NULL THEN
        success := TRUE;
        msg := 'Actualizado correctamente. Sin cambios en lotes.';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 3) incrementar lotes (1 por cada placa completada)
    -- ---------------------------------------------------------------
    UPDATE operacion.lotes
    SET
        registros_procesados = registros_procesados + 1,
        id_estado_lote_fk = CASE
            WHEN registros_procesados + 1 >= total_registros THEN 3
            ELSE id_estado_lote_fk
        END,
        fecha_ultima_actualizacion = NOW()
    WHERE id_lote = ANY(v_ids_lotes);

    lotes_afectados := array_length(v_ids_lotes, 1);

    success := TRUE;
    msg := 'Actualizado correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    lotes_afectados := 0;
END;
$$;