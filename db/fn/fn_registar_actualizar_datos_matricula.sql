CREATE OR REPLACE FUNCTION operacion.fn_registar_actualizar_datos_matricula(
    p_placa VARCHAR(20),
    p_fecha_matricula DATE,
    p_org_matricula VARCHAR(100),
    OUT success BOOLEAN,
    OUT msg TEXT
)
LANGUAGE plpgsql
AS
$$
DECLARE
    v_rows INTEGER;
BEGIN

    UPDATE operacion.vehiculos
    SET
        fecha_matricula = p_fecha_matricula,
        org_matricula = p_org_matricula,
        consulta_matricula = TRUE,
        fecha_actualizacion_matricula = NOW()
    WHERE nro_placa = UPPER(TRIM(p_placa));

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows = 0 THEN
        success := FALSE;
        msg := 'No se encontró vehículo con esa placa';
        RETURN;
    END IF;

    success := TRUE;
    msg := 'Datos de matrícula actualizados correctamente';

EXCEPTION
    WHEN OTHERS THEN
        success := FALSE;
        msg := SQLERRM;
END;
$$;