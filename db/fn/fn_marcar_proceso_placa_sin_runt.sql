CREATE OR REPLACE FUNCTION operacion.fn_marcar_proceso_placa_sin_runt(
    p_nro_placa VARCHAR(20),
    p_proceso   INTEGER,
    p_tipo_registro BOOLEAN,
    OUT success BOOLEAN,
    OUT msg TEXT,
    OUT lotes_afectados INTEGER,
    OUT placas_procesadas INTEGER
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_ids_lotes BIGINT[];
    v_contador_placas INTEGER := 0;
    v_contador_lotes INTEGER := 0;
    v_existe_placa BOOLEAN;
BEGIN
    -- Inicializar salidas
    success := FALSE;
    msg := '';
    lotes_afectados := 0;
    placas_procesadas := 0;

    -- ---------------------------------------------------------------
    -- validar proceso (solo 1 y 2 porque sin RUNT no necesita propietario)
    -- ---------------------------------------------------------------
    IF p_proceso NOT IN (1,2) THEN
        success := FALSE;
        msg := 'Proceso inválido. Para lotes sin RUNT solo se permiten procesos 1 (SOAT) y 2 (Automotor)';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- Verificar que la placa existe
    -- ---------------------------------------------------------------
    SELECT EXISTS (
        SELECT 1 
        FROM operacion.placas 
        WHERE nro_placa = UPPER(TRIM(p_nro_placa))
    ) INTO v_existe_placa;

    IF NOT v_existe_placa THEN
        success := FALSE;
        msg := 'Placa no encontrada';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 1) Actualizar el flag correspondiente SOLO para lotes sin RUNT
    --    y que NO estén completadas
    -- ---------------------------------------------------------------
    UPDATE operacion.placas p
    SET
        soat_rtm    = CASE WHEN p_proceso = 1 THEN TRUE ELSE p.soat_rtm END,
        automotor   = CASE WHEN p_proceso = 2 THEN TRUE ELSE p.automotor END,
        fecha_consulta = NOW(),
        registro_previo = p_tipo_registro
    FROM operacion.lotes l
    WHERE p.id_lote_fk = l.id_lote
      AND p.nro_placa = UPPER(TRIM(p_nro_placa))
      AND l.incluir_runt = FALSE  -- Solo lotes sin RUNT
      AND p.estado <> 'C'         -- No completadas
      AND (
            (p_proceso = 1 AND NOT p.soat_rtm) OR
            (p_proceso = 2 AND NOT p.automotor)
          );

    -- ---------------------------------------------------------------
    -- 2) Marcar como completas las placas que ahora cumplen la condición
    --    (sin RUNT: solo necesitan SOAT y AUTOMOTOR)
    -- ---------------------------------------------------------------
    WITH placas_a_completar AS (
        SELECT 
            p.id_placa,
            p.id_lote_fk
        FROM operacion.placas p
        JOIN operacion.lotes l ON p.id_lote_fk = l.id_lote
        WHERE p.nro_placa = UPPER(TRIM(p_nro_placa))
          AND l.incluir_runt = FALSE  -- Solo lotes sin RUNT
          AND p.estado <> 'C'         -- No completadas aún
          AND p.soat_rtm = TRUE       -- Tiene SOAT
          AND p.automotor = TRUE      -- Tiene AUTOMOTOR
          -- No importa el estado de propietario
    ),
    actualizadas AS (
        UPDATE operacion.placas p
        SET 
            estado = 'C',
            fecha_consulta = NOW()
        FROM placas_a_completar pc
        WHERE p.id_placa = pc.id_placa
          AND p.estado <> 'C'
        RETURNING p.id_placa, p.id_lote_fk
    )
    SELECT 
        array_agg(DISTINCT id_lote_fk) as lotes,
        COUNT(*) as total_placas
    INTO 
        v_ids_lotes,
        v_contador_placas
    FROM actualizadas;

    -- Si no se procesaron placas, salir
    IF v_contador_placas = 0 OR v_ids_lotes IS NULL THEN
        success := TRUE;
        msg := format('Placa %s actualizada. No cumple condiciones para completarse en lotes sin RUNT.', 
                      UPPER(TRIM(p_nro_placa)));
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 3) Actualizar los lotes afectados
    -- ---------------------------------------------------------------
    WITH conteo_por_lote AS (
        SELECT 
            id_lote_fk,
            COUNT(*) as completadas_en_lote
        FROM operacion.placas
        WHERE nro_placa = UPPER(TRIM(p_nro_placa))
          AND estado = 'C'
          AND id_lote_fk = ANY(v_ids_lotes)
          AND fecha_consulta = NOW()  -- Solo las recién actualizadas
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

    -- Obtener cantidad de lotes afectados
    SELECT COUNT(DISTINCT id_lote_fk)
    INTO v_contador_lotes
    FROM operacion.placas
    WHERE nro_placa = UPPER(TRIM(p_nro_placa))
      AND id_lote_fk = ANY(v_ids_lotes)
      AND estado = 'C'
      AND fecha_consulta = NOW();

    -- Asignar resultados
    lotes_afectados := v_contador_lotes;
    placas_procesadas := v_contador_placas;
    success := TRUE;
    msg := format('Placa %s: %s placas marcadas como completas en %s lotes (sin RUNT).', 
                  UPPER(TRIM(p_nro_placa)), v_contador_placas, v_contador_lotes);

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
    lotes_afectados := 0;
    placas_procesadas := 0;
END;
$$;