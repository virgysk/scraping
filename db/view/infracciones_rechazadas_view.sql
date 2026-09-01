CREATE OR REPLACE VIEW operacion.infracciones_rechazadas_view AS
with con_fuentes_vivas as (
	select i.fuente
	from operacion.infracciones i
	join operacion.estado_infraccion ei
	on i.id_estado_fk = ei.id
	where ei.id_tipo_fk not in('RZSI','INRE')
	and i.fuente is NOT null
)
select 
	i.nro_infraccion,
	i.url_video,
	i.url_imagen,
	i.url_zoom,
	i.fecha_infraccion
from operacion.infracciones i 
join operacion.estado_infraccion ei
on i.id_estado_fk = ei.id
left join con_fuentes_vivas cf
on i.nro_infraccion = cf.fuente
where ei.id_tipo_fk in('RZSI','INRE')
and cf.fuente is null