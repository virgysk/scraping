-- Database: undercover_agent

-- DROP DATABASE IF EXISTS undercover_agent;

CREATE DATABASE undercover_agent
    WITH
    OWNER = admin
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;

-- EXTENSIONS --
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- SCHEMA ---

-- ---------------- ------- ----- --
-- PARAMETROS
-- ---------------- ------- ----- --
CREATE SCHEMA parametros;

CREATE TABLE parametros.departamentos (
    id_departamento BIGINT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE parametros.municipios (
    id_municipio BIGINT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    divipo BIGINT NOT NULL UNIQUE,
    id_departamento_fk BIGINT NOT NULL,

    CONSTRAINT fk_municipio_departamento
        FOREIGN KEY (id_departamento_fk)
        REFERENCES parametros.departamentos (id_departamento)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Índice para el JOIN municipios -> departamentos
CREATE INDEX idx_municipios_id_departamento_fk
ON parametros.municipios (id_departamento_fk);

-- Índice para el ORDER BY en municipios
CREATE INDEX idx_municipios_id_municipio
ON parametros.municipios (id_municipio);

-- Índice para el ORDER BY en departamentos
CREATE INDEX idx_departamentos_id_departamento
ON parametros.departamentos (id_departamento);


-- Índice para el JOIN municipios -> departamentos
CREATE INDEX idx_municipios_id_departamento_fk
ON parametros.municipios (id_departamento_fk);


CREATE INDEX idx_municipios_nombre
ON parametros.municipios (nombre);

CREATE INDEX idx_departamentos_nombre
ON parametros.departamentos (nombre);

CREATE TABLE parametros.organismos (
    id_organismo BIGINT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    jurisdiccion varchar(5),
    categoria VARCHAR(10),
    abreviatura VARCHAR(100),
    estado VARCHAR(10)
);

COMMENT ON COLUMN parametros.organismos.id_organismo
IS 'Esta columna corresponde al DIVIPO del municipio';

CREATE TABLE IF NOT EXISTS parametros.color
(
    id_color integer NOT NULL,
    color_desc text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT color_pkey PRIMARY KEY (id_color)
);

CREATE TABLE IF NOT EXISTS parametros.combustibles
(
    id_combustible integer NOT NULL,
    descripcion text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT combustibles_pkey PRIMARY KEY (id_combustible)
);

CREATE TABLE IF NOT EXISTS parametros.linea
(
    id_codigows_linea integer NOT NULL,
    id_codigomarca_linea integer,
    id_codigo_linea integer,
    tipo_linea_desc text,
    CONSTRAINT pk_linea PRIMARY KEY (id_codigows_linea)
);

CREATE TABLE IF NOT EXISTS parametros.marcas
(
    id_marca integer NOT NULL,
    marca_desc text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT pk_tipo_marca PRIMARY KEY (id_marca)
);

CREATE TABLE IF NOT EXISTS parametros.modalidad_transporte
(
    id_modalidad integer NOT NULL,
    modalidad_desc text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT modalidad_transporte_pkey PRIMARY KEY (id_modalidad)
);

CREATE TABLE IF NOT EXISTS parametros.tipo_carroceria
(
    id_tipo_carroceria integer NOT NULL,
    tipo_carroceria_desc text COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT pk_tipo_carroceria PRIMARY KEY (id_tipo_carroceria)
);

CREATE TABLE IF NOT EXISTS parametros.tipo_documentos
(
    id_tipo_doc integer NOT NULL,
    nombre_tipo character varying(50) COLLATE pg_catalog."default" NOT NULL,
    abreviatura character varying(5) COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT tipo_documentos_pkey PRIMARY KEY (id_tipo_doc)
);

CREATE TABLE IF NOT EXISTS parametros.tipo_servicios
(
    id_tipo_servicio integer NOT NULL,
    tipo_ser_desc character varying(50) COLLATE pg_catalog."default" NOT NULL,
    id_tipo_servicio_simit integer,
    CONSTRAINT tipo_servicios_pkey PRIMARY KEY (id_tipo_servicio)
);

CREATE TABLE IF NOT EXISTS parametros.tipo_vehiculos
(
    id_tipo_vehiculo integer NOT NULL,
    tipo_veh_desc character varying(50) COLLATE pg_catalog."default" NOT NULL,
    id_tipo_vehiculo_simit integer,
    CONSTRAINT tipo_vehiculos_pkey PRIMARY KEY (id_tipo_vehiculo)
);

-- ---------------- ------- ----- --
-- AUTENTICACION
-- ---------------- ------- ----- --
CREATE SCHEMA IF NOT EXISTS autenticacion
    AUTHORIZATION admin;

CREATE TABLE autenticacion.perfiles (
    id_perfil SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    estado BOOLEAN DEFAULT TRUE,
    fecha_registro TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

CREATE TABLE autenticacion.modulos (
    id_modulo SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    estado BOOLEAN DEFAULT TRUE,
    fecha_registro TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

CREATE TABLE autenticacion.perfiles_modulos (
    id_perfil_modulo SERIAL PRIMARY KEY,
    id_perfil_fk INTEGER NOT NULL,
    id_modulo_fk INTEGER NOT NULL,
    fecha_registro TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),

    CONSTRAINT fk_pm_perfil
        FOREIGN KEY (id_perfil_fk)
        REFERENCES autenticacion.perfiles (id_perfil)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_pm_modulo
        FOREIGN KEY (id_modulo_fk)
        REFERENCES autenticacion.modulos (id_modulo)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT uq_perfil_modulo UNIQUE (id_perfil_fk, id_modulo_fk)
);

CREATE TABLE autenticacion.usuarios (
    id_usuario BIGINT PRIMARY KEY,
    nombres VARCHAR(150) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    username VARCHAR(100) NOT NULL,
    contrasena TEXT NOT NULL,
    correo VARCHAR(150) NOT NULL,
    id_perfil_fk INTEGER NOT NULL,
    fecha_registro TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),

    CONSTRAINT fk_usuario_perfil
        FOREIGN KEY (id_perfil_fk)
        REFERENCES autenticacion.perfiles (id_perfil)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ---------------- ------- ----- --
-- SUSCRIPCION
-- ---------------- ------- ----- --

CREATE SCHEMA IF NOT EXISTS suscripcion
    AUTHORIZATION admin;

CREATE TABLE suscripcion.combos (
    id_combo SERIAL PRIMARY KEY,
    descripcion TEXT NOT NULL
);
insert INTO suscripcion.combos(descripcion)
values('RTM/SAOT'),('INFORMACION COMPLETA');

CREATE TABLE IF NOT EXISTS suscripcion.clientes
(
    id_cliente bigint NOT NULL,
    razon_social character varying(255) COLLATE pg_catalog."default" NOT NULL,
    direccion character varying(255) COLLATE pg_catalog."default",
    correo character varying(150) COLLATE pg_catalog."default",
    telefono character varying(50) COLLATE pg_catalog."default",
    id_combo_fk integer NOT NULL,
    estado boolean DEFAULT true,
    bearer text COLLATE pg_catalog."default",
    fecha_bearer timestamp without time zone,
    fecha_registro timestamp without time zone DEFAULT now(),
    id_municipio_fk bigint NOT NULL,
    id_tipo_doc_fk bigint NOT NULL,
    CONSTRAINT clientes_pkey PRIMARY KEY (id_cliente),
    CONSTRAINT fk_clientes_combo FOREIGN KEY (id_combo_fk)
        REFERENCES suscripcion.combos (id_combo) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_clientes_municipio FOREIGN KEY (id_municipio_fk)
        REFERENCES parametros.municipios (id_municipio) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_clientes_tipo_doc FOREIGN KEY (id_tipo_doc_fk)
        REFERENCES parametros.tipo_documentos (id_tipo_doc) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE INDEX idx_clientes_combo
ON suscripcion.clientes (id_combo_fk);

CREATE UNIQUE INDEX uq_clientes_correo
ON suscripcion.clientes (correo);

CREATE INDEX idx_clientes_municipio
ON suscripcion.clientes(id_municipio_fk);

CREATE INDEX idx_clientes_tipo_doc
ON suscripcion.clientes(id_tipo_doc_fk);

CREATE TABLE suscripcion.clientes_usuarios (
    id_cliente_usuario BIGINT PRIMARY KEY,
    id_cliente_fk INTEGER NOT NULL,
    id_usuario_fk BIGINT NOT NULL,
    fecha_registro TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),

    CONSTRAINT fk_cu_cliente
        FOREIGN KEY (id_cliente_fk)
        REFERENCES suscripcion.clientes (id_cliente)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_cu_usuario
        FOREIGN KEY (id_usuario_fk)
        REFERENCES autenticacion.usuarios (id_usuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT uq_cliente_usuario UNIQUE (id_cliente_fk, id_usuario_fk)
);

CREATE INDEX idx_cu_cliente
ON suscripcion.clientes_usuarios (id_cliente_fk);

CREATE INDEX idx_cu_usuario
ON suscripcion.clientes_usuarios (id_usuario_fk);

-- ---------------- ------- ----- --
-- OPERACION
-- ---------------- ------- ----- --
CREATE SCHEMA operacion;

CREATE TABLE operacion.estados_lotes (
    id_estado_lote SERIAL PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL
);

CREATE UNIQUE INDEX uq_estados_lotes_descripcion
ON operacion.estados_lotes (descripcion);

INSERT INTO operacion.estados_lotes (descripcion)
VALUES ('PENDIENTE'), ('PROCESANDO'), ('FINALIZADO');

CREATE SEQUENCE operacion.seq_lotes
    START WITH 1
    INCREMENT BY 1
    MINVALUE 1
    NO MAXVALUE
    CACHE 1;

CREATE TABLE IF NOT EXISTS operacion.lotes
(
    id_lote bigint NOT NULL,
    fecha_registro timestamp without time zone DEFAULT now(),
    id_cliente_fk integer NOT NULL,
    id_estado_lote_fk integer NOT NULL,
    total_registros bigint,
    registros_procesados bigint DEFAULT 0,
    fecha_ultima_actualizacion timestamp without time zone,
    id_usuario_fk bigint,
    incluir_runt boolean NOT NULL DEFAULT true,
    origen operacion.origen_lote,
    CONSTRAINT lotes_pkey PRIMARY KEY (id_lote),
    CONSTRAINT fk_lote_cliente FOREIGN KEY (id_cliente_fk)
        REFERENCES suscripcion.clientes (id_cliente) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_lote_estado FOREIGN KEY (id_estado_lote_fk)
        REFERENCES operacion.estados_lotes (id_estado_lote) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT lotes_id_usuario_fk_fkey FOREIGN KEY (id_usuario_fk)
        REFERENCES autenticacion.usuarios (id_usuario) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE SET NULL
)

CREATE TABLE operacion.placas (
    id_placa SERIAL PRIMARY KEY,
    nro_placa VARCHAR(10) NOT NULL,
    id_lote_fk BIGINT NOT NULL,
    fecha_registro TIMESTAMP DEFAULT NOW(),
    fecha_consulta TIMESTAMP,
    estado CHAR(1) NOT NULL DEFAULT 'P',
    soat_rtm BOOLEAN DEFAULT FALSE,
    automotor BOOLEAN DEFAULT FALSE,
    propietario BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_placa_lote
        FOREIGN KEY (id_lote_fk)
        REFERENCES operacion.lotes (id_lote)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT chk_placas_estado
        CHECK (estado IN ('P', 'C'))
);

COMMENT ON COLUMN operacion.placas.estado
IS 'P = Pendiente, C = Consultada';

CREATE INDEX idx_placas_lote_fk
ON operacion.placas(id_lote_fk);

CREATE UNIQUE INDEX uq_placa_lote
ON operacion.placas (id_lote_fk, nro_placa);

CREATE TABLE operacion.propietarios (
    id_propietario SERIAL PRIMARY KEY,
    nro_placa VARCHAR(20) NOT NULL UNIQUE,
    tipo_documento VARCHAR(70) NOT NULL,
    numero_documento VARCHAR(50) NOT NULL,
    primer_nombre VARCHAR(100),
    segundo_nombre VARCHAR(100),
    primer_apellido VARCHAR(100),
    segundo_apellido VARCHAR(100),
    estado_persona VARCHAR(20),
    celular VARCHAR(100),
    correo_electronico VARCHAR(500),
    direccion VARCHAR(500),
    municipio VARCHAR(200),
    departamento VARCHAR(200),
    principal VARCHAR(10),
    telefono VARCHAR(100),
    fax VARCHAR(100),
    tipo_direccion VARCHAR(50),
    estado_direccion VARCHAR(20),
    direccion_migrada VARCHAR(20),
    fecha_registro_runt DATE,
    fecha_registro TIMESTAMP DEFAULT NOW(),
    fecha_actualizacion TIMESTAMP
);

-- búsquedas por placa
CREATE INDEX idx_propietarios_placa
ON operacion.propietarios (nro_placa);

-- búsquedas por documento
CREATE INDEX idx_propietarios_documento
ON operacion.propietarios (numero_documento);

-- búsquedas por correo
CREATE INDEX idx_propietarios_correo
ON operacion.propietarios (correo_electronico);

CREATE OR REPLACE FUNCTION operacion.fn_propietarios_set_fecha_actualizacion()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_actualizacion = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_propietarios_update
BEFORE UPDATE ON operacion.propietarios
FOR EACH ROW
EXECUTE FUNCTION operacion.fn_propietarios_set_fecha_actualizacion();

CREATE TABLE operacion.vehiculos (
    id_vehiculo SERIAL PRIMARY KEY,
    nro_placa VARCHAR(20) NOT NULL UNIQUE,
    clase_vehiculo TEXT,
    marca_vehiculo TEXT,
    linea_vehiculo TEXT,
    carroceria TEXT,
    color TEXT,
    modelo TEXT,
    cilindraje TEXT,
    capacidad_carga TEXT,
    numero_motor TEXT,
    numero_serie TEXT,
    numero_chasis TEXT,
    vin TEXT,
    origen_registro TEXT,
    registro TEXT,
    servicio TEXT,
    capacidad_pasajeros TEXT,
    peso_bruto_vehicular_kg TEXT,
    capacidad_carga_ton TEXT,
    numero_aceptacion TEXT,
    numero_levante TEXT,
    vehiculo_inscrito_runt TEXT,
    realizo_auto_declaracion TEXT,
    auto_declaracion_aprobada_ot TEXT,
    posee_gravamenes TEXT,
    soat_vigente TEXT,
    rtm_vigente TEXT,
    tipo_revision TEXT,
    certificaciones_vigentes TEXT,
    estado_registro_vehiculo TEXT,
    numero_revision TEXT,
    tipo_documento_cda TEXT,
    numero_documento_cda TEXT,
    nombre_cda TEXT,
    fecha_expedicion_rmt DATE,
    fecha_vigencia_rtm DATE,
    numero_poliza TEXT,
    aseguradora TEXT,
    fecha_inicio_soat DATE,
    fecha_vencimiento_soat DATE,
    fecha_expedicion_soat DATE,
    fecha_registro TIMESTAMP DEFAULT NOW(),
    fecha_actualizacion TIMESTAMP
);

ALTER TABLE operacion.vehiculos
ADD COLUMN fecha_matricula DATE,
ADD COLUMN org_matricula VARCHAR(100),
ADD COLUMN consulta_matricula BOOLEAN DEFAULT FALSE,
ADD COLUMN fecha_actualizacion_matricula TIMESTAMP;

CREATE OR REPLACE FUNCTION operacion.fn_set_fecha_actualizacion()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_actualizacion = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_vehiculos_update
BEFORE UPDATE ON operacion.vehiculos
FOR EACH ROW
EXECUTE FUNCTION operacion.fn_set_fecha_actualizacion();

CREATE TABLE operacion.tipo_consultas (
    id_tipo_consulta SERIAL PRIMARY KEY,
    desc_consulta    VARCHAR(150) NOT NULL
);

insert INTO operacion.tipo_consultas(desc_consulta)
values('RTM/SOAT'),('AUTOMOTOR'),('PROPIETARIO');

CREATE TABLE operacion.log_error_consulta (
    id_log_error        SERIAL PRIMARY KEY,
    id_lote_fk          BIGINT NOT NULL,
    nro_placa           VARCHAR(20) NOT NULL,
    id_tipo_consulta_fk INTEGER NOT NULL,
    descripcion_error   TEXT NOT NULL,
    fecha_registro      TIMESTAMP DEFAULT NOW(),

    CONSTRAINT fk_log_error_lote
        FOREIGN KEY (id_lote_fk)
        REFERENCES operacion.lotes(id_lote)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_log_error_tipo_consulta
        FOREIGN KEY (id_tipo_consulta_fk)
        REFERENCES operacion.tipo_consultas(id_tipo_consulta)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);
CREATE INDEX idx_log_error_lote     ON operacion.log_error_consulta(id_lote_fk);
CREATE INDEX idx_log_error_placa    ON operacion.log_error_consulta(nro_placa);
CREATE INDEX idx_log_error_tipo     ON operacion.log_error_consulta(id_tipo_consulta_fk);