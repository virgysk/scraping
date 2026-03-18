CREATE OR REPLACE VIEW parametros.municipios_departamentos_view AS
SELECT 
    m.id_municipio,
    m.nombre AS nombre_municipio,
    m.divipo,
    d.id_departamento,
    d.nombre AS nombre_departamento,
    m.nombre || ' - ' || d.nombre AS municipio_departamento
FROM parametros.municipios m
JOIN parametros.departamentos d
    ON m.id_departamento_fk = d.id_departamento
ORDER BY d.id_departamento, m.id_municipio;