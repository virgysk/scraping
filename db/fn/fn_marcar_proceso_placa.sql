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
    v_registros RECORD;
    v_contador INTEGER := 0;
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
    -- 1) actualizar flag SOLO si cambia (solo para ocurrencias NO completadas)
    -- ---------------------------------------------------------------
    UPDATE operacion.placas
    SET
        soat_rtm    = CASE WHEN p_proceso = 1 THEN TRUE ELSE soat_rtm END,
        automotor   = CASE WHEN p_proceso = 2 THEN TRUE ELSE automotor END,
        propietario = CASE WHEN p_proceso = 3 THEN TRUE ELSE propietario END,
        fecha_consulta = NOW()
    WHERE nro_placa = UPPER(TRIM(p_nro_placa))
      AND estado <> 'C'  -- Solo actualizar si NO está completada
      AND (
            (p_proceso = 1 AND NOT soat_rtm) OR
            (p_proceso = 2 AND NOT automotor) OR
            (p_proceso = 3 AND NOT propietario)
          );

    -- ---------------------------------------------------------------
    -- 2) procesar cada lote por separado según su incluir_runt
    --    Obtener SOLO las ocurrencias NO completadas
    -- ---------------------------------------------------------------
    FOR v_registros IN (
        SELECT 
            p.id_placa,
            p.id_lote_fk,
            p.soat_rtm,
            p.automotor,
            p.propietario,
            p.estado,
            l.incluir_runt,
            l.total_registros,
            l.registros_procesados
        FROM operacion.placas p
        JOIN operacion.lotes l ON p.id_lote_fk = l.id_lote
        WHERE p.nro_placa = UPPER(TRIM(p_nro_placa))
          AND p.estado <> 'C'  -- Solo placas NO completadas
    ) LOOP
        -- Determinar si la placa está completa según el lote
        IF (
            (v_registros.incluir_runt = TRUE AND 
             v_registros.soat_rtm AND 
             v_registros.automotor AND 
             v_registros.propietario)
            OR
            (v_registros.incluir_runt = FALSE AND 
             v_registros.soat_rtm AND 
             v_registros.automotor)
        ) THEN
            -- Marcar esta placa como completada en este lote específico
            UPDATE operacion.placas
            SET estado = 'C'
            WHERE id_placa = v_registros.id_placa
              AND estado <> 'C';

            -- Acumular lote para actualizar después
            v_ids_lotes := array_append(v_ids_lotes, v_registros.id_lote_fk);
            v_contador := v_contador + 1;
        END IF;
    END LOOP;

    -- Si no hay lotes afectados
    IF v_ids_lotes IS NULL OR array_length(v_ids_lotes, 1) = 0 THEN
        success := TRUE;
        msg := 'Actualizado correctamente. Sin cambios en lotes.';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 3) actualizar los lotes afectados (contando cuántas placas 
    --    se completaron por lote en esta ejecución)
    -- ---------------------------------------------------------------
    WITH conteo_por_lote AS (
        SELECT 
            id_lote_fk,
            COUNT(*) as completadas_en_lote
        FROM operacion.placas
        WHERE nro_placa = UPPER(TRIM(p_nro_placa))
          AND estado = 'C'
          AND id_lote_fk = ANY(v_ids_lotes)
          -- Solo contar las que se completaron en esta ejecución
          AND fecha_consulta = NOW()
        GROUP BY id_lote_fk
    )
    UPDATE operacion.lotes l
    SET
        registros_procesados = l.registros_procesados + c.completadas_en_lote,
        id_estado_lote_fk = CASE
            WHEN l.registros_procesados + c.completadas_en_lote >= l.total_registros THEN 3
            ELSE l.id_estado_lote_fk
        END,
        fecha_ultima_actualizacion = NOW()
    FROM conteo_por_lote c
    WHERE l.id_lote = c.id_lote_fk;

    lotes_afectados := array_length(v_ids_lotes, 1);

    success := TRUE;
    msg := format('Actualizado correctamente. %s placas marcadas como completadas en %s lotes.', 
                  v_contador, lotes_afectados);

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    lotes_afectados := 0;
END;
$$;