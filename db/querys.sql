INSERT INTO operacion.lotes (id_lote, nombre)
VALUES (nextval('operacion.seq_lotes'), 'Lote 001');

SELECT nextval('operacion.seq_lotes');


insert INTO suscripcion.clientes(razon_social,direccion,correo,telefono,id_combo_fk)
values('12345','CALLE TAL CON TAL','noreporta@noreporta.co','55555555',2);


SELECT *
FROM operacion.fn_registar_placas_lote_masivo(
    3,
    ARRAY['ABC123','XYZ999','TTT111']
);

SELECT *
FROM operacion.fn_registar_placas_lote_masivo(
    3,
    string_to_array('AAA111,BBB222,CCC333', ',')
);