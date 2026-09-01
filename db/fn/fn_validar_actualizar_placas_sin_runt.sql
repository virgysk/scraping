CREATE OR REPLACE FUNCTION operacion.fn_validar_actualizar_placas_sin_runt(
    p_id_lote     BIGINT,
    OUT success      BOOLEAN,
    OUT msg          TEXT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    reg record;
    v_fecha_soat DATE;
    v_fecha_rtm  DATE;
    v_fecha_matricula  DATE;
    v_modelo  INTEGER;
    v_anos INTEGER;
    v_tipo_servicio TEXT;
    v_soat_vigente BOOLEAN;
    v_rtm_vigente BOOLEAN;
    v_matricula_vigente BOOLEAN;
    v_automotor_marcado BOOLEAN := FALSE;
BEGIN
    success := FALSE;
    msg := '';

    -- ---------------------------------------------------------------
    -- 1) Validar lote
    -- ---------------------------------------------------------------
    IF NOT EXISTS (
        SELECT 1 
        FROM operacion.lotes 
        WHERE id_lote = p_id_lote 
          AND incluir_runt = FALSE 
          AND id_estado_lote_fk IN (1, 2)
    ) THEN
        success := FALSE;
        msg := 'Lote no existe, no es sin RUNT o no está en estado válido (1,2)';
        RETURN;
    END IF;

    -- ---------------------------------------------------------------
    -- 2) Procesar placas del lote
    -- ---------------------------------------------------------------
    FOR reg IN (
        SELECT DISTINCT p.nro_placa
        FROM operacion.placas p
        WHERE p.id_lote_fk = p_id_lote
          AND p.estado <> 'C'
    )
    LOOP 
        -- Obtener datos del vehículo
        SELECT
            fecha_vencimiento_soat,
            fecha_vigencia_rtm,
            fecha_matricula,
            modelo::integer,
            UPPER(servicio)
        INTO 
            v_fecha_soat, 
            v_fecha_rtm, 
            v_fecha_matricula, 
            v_modelo,
            v_tipo_servicio
        FROM operacion.vehiculos
        WHERE nro_placa = reg.nro_placa
          AND modelo IS NOT NULL
          AND modelo <> ''
          AND fecha_vencimiento_soat IS NOT NULL;

        -- Si no hay datos suficientes, saltar
        IF v_fecha_soat IS NULL OR v_modelo IS NULL THEN
            CONTINUE;
        END IF;

        -- ---------------------------------------------------------------
        -- 3) Validar vigencia de fechas
        -- ---------------------------------------------------------------
        v_soat_vigente := v_fecha_soat >= CURRENT_DATE;
        v_rtm_vigente := COALESCE(v_fecha_rtm, '1990-01-01') >= CURRENT_DATE;
        
        -- Calcular años según tipo de servicio
        v_anos :=   CASE
                        WHEN v_tipo_servicio = 'PUBLICO' THEN 2
                        ELSE 5
                    END;
        
        v_matricula_vigente := COALESCE(v_fecha_matricula, '1990-01-01') + (v_anos || ' years')::INTERVAL >= CURRENT_DATE;

        -- ---------------------------------------------------------------
        -- 4) Marcar automotor (si no está marcado)
        -- ---------------------------------------------------------------
        -- Verificar si el automotor ya está marcado
        IF EXISTS (
            SELECT 1 
            FROM operacion.placas 
            WHERE nro_placa = reg.nro_placa 
              AND id_lote_fk = p_id_lote
              AND automotor = TRUE
        ) THEN
            v_automotor_marcado := TRUE;
        END IF;

        -- Si el modelo es válido y el automotor no está marcado, marcarlo
        IF v_modelo IS NOT NULL AND NOT v_automotor_marcado THEN
            PERFORM operacion.fn_marcar_proceso_placa_sin_runt(reg.nro_placa, 2,false);
        END IF;

        -- ---------------------------------------------------------------
        -- 5) Marcar SOAT si cumple condiciones
        -- ---------------------------------------------------------------
        -- SOAT vigente Y (RTM vigente O Matrícula vigente)
        IF v_soat_vigente AND (v_rtm_vigente OR v_matricula_vigente) THEN
            PERFORM operacion.fn_marcar_proceso_placa_sin_runt(reg.nro_placa, 1,true);
        END IF;

    END LOOP;

    success := TRUE;
    msg := 'Placas actualizadas correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;