select * from operacion.vehiculos

ABC123

SELECT *
FROM operacion.fn_registar_actualizar_rtm_soat(
    'ABC123',
    'REV002',
    'NIT',
    '900123456',
    'CDA Centro',
    '2025-03-01',
    '2026-01-02', --
    'POL123',
    'SURA',
    '2025-03-01',
    '2026-01-02', -- 
    '2025-01-01'
);


select * from operacion.vehiculos
where nro_placa = 'WWW123'

SELECT *
FROM operacion.fn_registar_actualizar_rtm_soat(
    'ABC123',
    'REV002',
    'NIT',
    '900123456',
    'CDA Centro',
    '2025-03-01',
    '2026-01-01', --
    'POL123',
    'SURA',
    '2025-03-01',
    '2026-01-01', --
    '2025-01-01',
    '',
    ''
);

select * from operacion.vehiculos;
select * from operacion.propietarios;
select * from operacion.lotes;
select * from operacion.placas;


select * from operacion.fn_registar_placas_lote('QWE124',3);


select * from operacion.placas
where nro_placa = 'BHG090';

select * from operacion.vehiculos
where nro_placa = 'BHG090';

select * from operacion.propietarios
where nro_placa = 'BHG090';

select * from operacion.fn_marcar_proceso_placa('BHG090',3);


select * from operacion.lotes
where id_lote in(22,23);

SELECT *
FROM operacion.fn_registar_actualizar_propietario(
    'ABC123','CEDULA CIUDADANIA','12345678',
    'JUAN','CARLOS','PEREZ','LOPEZ','ACTIVO',
    '3001234567','juan@mail.com',
    'CALLE 10 #20-30','MEDELLIN','ANTIOQUIA',
    'SI','6041234567',NULL,'RESIDENCIAL','ACTIVA','NO','2024-01-01'
);

SELECT *
FROM operacion.fn_registrar_actualizar_vehiculo(
    'ABC123',
    'AUTOMOVIL',
    'RENAULT',
    'COROLLA',
    'SEDAN',
    'BLANCO',
    '2022',
    '1800',
    '500',
    'MTR12345',
    'SER98765',
    'CHS45678',
    'VIN123456789',
    'RUNT',
    'ACTIVO',
    'PARTICULAR',
    '5',
    '1800',
    '0.5',
    'SI',
    'SI',
    'SI',
    'NO',
    'NO',
    'NO',
    'SI',
    'SI',
    'TECNOMECANICA',
    'NINGUNA',
    'ACTIVO'
);