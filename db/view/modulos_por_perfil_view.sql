-- View: autenticacion.modulos_perfil_view

-- DROP VIEW autenticacion.modulos_perfil_view;

CREATE OR REPLACE VIEW autenticacion.modulos_perfil_view
 AS
 SELECT p.id_perfil,
    p.nombre AS nombre_perfil,
    m.id_modulo,
    m.nombre AS nombre_modulo,
    m.descripcion AS descripcion_modulo,
    m.estado AS estado_modulo,
    CASE
        WHEN pm.id_perfil_modulo IS NOT NULL THEN true
        ELSE false
    END AS asignado
FROM autenticacion.perfiles p
CROSS JOIN autenticacion.modulos m
LEFT JOIN autenticacion.perfiles_modulos pm
ON pm.id_perfil_fk = p.id_perfil
AND pm.id_modulo_fk = m.id_modulo;
