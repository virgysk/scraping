CREATE OR REPLACE FUNCTION operacion.fn_registrar_error_consulta(
    p_nro_placa          VARCHAR(20),
    p_id_tipo_consulta   INTEGER,
    p_descripcion_error  TEXT,
    OUT success          BOOLEAN,
    OUT msg              TEXT
)
LANGUAGE plpgsql
AS
$$
BEGIN
    p_nro_placa = UPPER(TRIM(p_nro_placa));

    IF p_nro_placa IS NULL OR p_nro_placa = '' THEN
        success := FALSE;
        msg := 'nro_placa es obligatorio';
        RETURN;
    END IF;

    INSERT INTO operacion.log_error_consulta (
        id_lote_fk,
        nro_placa,
        id_tipo_consulta_fk,
        descripcion_error
    )
    SELECT 
        pa.id_lote_fk,
        pa.nro_placa,
        p_id_tipo_consulta,
        p_descripcion_error
    FROM operacion.placas pa
    JOIN operacion.lotes l
    ON pa.id_lote_fk = l.id_lote
    AND l.id_estado_lote_fk = 1
    WHERE pa.nro_placa = p_nro_placa;

    success := TRUE;
    msg := 'Error registrado correctamente';

EXCEPTION WHEN OTHERS THEN
    success := FALSE;
    msg := SQLERRM;
END;
$$;