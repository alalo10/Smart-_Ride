-- =====================================================================
-- Smart Ride UIS · Plataforma NFC para Vehículos de Movilidad Personal
-- V1__esquema.sql · Esquema inicial (PostgreSQL 16)
--
-- Corresponde a la página 1 de docs/BD_TG.drawio y al resumen de diseño.
-- Convención: en SQL los nombres van en minúscula con guion bajo
-- (IdUsuario en el diagrama = id_usuario aquí). Spring Boot hace esa
-- conversión sola entre los atributos Java (idUsuario) y las columnas.
--
-- Flyway ejecuta este archivo una sola vez. Nunca lo edites después de
-- aplicado: cualquier cambio va en una migración nueva (V3__..., V4__...).
-- =====================================================================


-- ---------------------------------------------------------------------
-- USUARIO: estudiantes, vigilantes y administradores
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rol                         VARCHAR(15)  NOT NULL,
    codigo_estudiantil          VARCHAR(12)  UNIQUE,
    nombre_usuario              VARCHAR(50)  UNIQUE,
    password_hash               VARCHAR(255),
    debe_cambiar_password       BOOLEAN      NOT NULL DEFAULT FALSE,
    tipo_documento              VARCHAR(10),
    documento                   VARCHAR(20)  UNIQUE,
    nombres                     VARCHAR(80)  NOT NULL,
    apellidos                   VARCHAR(80)  NOT NULL,
    genero                      VARCHAR(20),
    fecha_nacimiento            DATE,
    celular                     VARCHAR(15),
    correo_institucional        VARCHAR(120) UNIQUE,
    correo_verificado           BOOLEAN      NOT NULL DEFAULT FALSE,
    foto_persona                VARCHAR(500),
    estado_perfil               VARCHAR(15)  NOT NULL DEFAULT 'PRE_REGISTRADO',
    autoriza_tratamiento_datos  BOOLEAN      NOT NULL DEFAULT FALSE,
    fecha_autorizacion          TIMESTAMPTZ,
    activo                      BOOLEAN      NOT NULL DEFAULT TRUE,
    fecha_baja                  TIMESTAMPTZ,
    id_usuario_crea             BIGINT       REFERENCES usuario (id_usuario),
    fecha_registro              TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT ck_usuario_rol
        CHECK (rol IN ('ESTUDIANTE', 'VIGILANTE', 'ADMINISTRADOR')),
    CONSTRAINT ck_usuario_tipo_documento
        CHECK (tipo_documento IN ('CC', 'TI', 'CE', 'PPT', 'PASAPORTE')),
    CONSTRAINT ck_usuario_genero
        CHECK (genero IN ('MASCULINO', 'FEMENINO', 'OTRO', 'NO_INFORMA')),
    CONSTRAINT ck_usuario_estado_perfil
        CHECK (estado_perfil IN ('PRE_REGISTRADO', 'COMPLETO')),
    -- El estudiante entra con su código; vigilantes y administradores con nombre de usuario.
    CONSTRAINT ck_usuario_credencial CHECK (
        (rol = 'ESTUDIANTE' AND codigo_estudiantil IS NOT NULL AND nombre_usuario IS NULL)
        OR (rol <> 'ESTUDIANTE' AND nombre_usuario IS NOT NULL AND codigo_estudiantil IS NULL)
    ),
    -- Vigilantes y administradores se crean ya completos, con contraseña temporal.
    CONSTRAINT ck_usuario_personal_completo CHECK (
        rol = 'ESTUDIANTE' OR (estado_perfil = 'COMPLETO' AND password_hash IS NOT NULL)
    ),
    -- Nombres y apellidos los escribe el administrador desde el pre-registro (copiados del carné).
    CONSTRAINT ck_usuario_nombres
        CHECK (length(trim(nombres)) > 0 AND length(trim(apellidos)) > 0),
    -- Un estudiante solo queda COMPLETO con todos sus datos, contraseña y consentimiento.
    CONSTRAINT ck_usuario_estudiante_completo CHECK (
        rol <> 'ESTUDIANTE' OR estado_perfil <> 'COMPLETO'
        OR (tipo_documento IS NOT NULL AND documento IS NOT NULL AND correo_institucional IS NOT NULL
            AND correo_verificado AND password_hash IS NOT NULL AND autoriza_tratamiento_datos)
    ),
    CONSTRAINT ck_usuario_fecha_autorizacion
        CHECK (NOT autoriza_tratamiento_datos OR fecha_autorizacion IS NOT NULL),
    CONSTRAINT ck_usuario_baja
        CHECK (activo OR fecha_baja IS NOT NULL)
);

COMMENT ON TABLE usuario IS
    'Estudiantes, vigilantes y administradores. Baja lógica con activo/fecha_baja, nunca borrado.';
COMMENT ON COLUMN usuario.password_hash IS
    'Hash BCrypt de la contraseña. Nunca la contraseña en texto plano. Nulo mientras el estudiante está pre-registrado.';
COMMENT ON COLUMN usuario.foto_persona IS
    'Ruta del archivo dentro del volumen de fotos, por ejemplo usuarios/15/foto.jpg.';


-- ---------------------------------------------------------------------
-- TOKEN_VERIFICACION: códigos para verificar correo y recuperar contraseña
-- ---------------------------------------------------------------------
CREATE TABLE token_verificacion (
    id_token          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario        BIGINT       NOT NULL REFERENCES usuario (id_usuario),
    tipo              VARCHAR(20)  NOT NULL,
    codigo_hash       VARCHAR(255) NOT NULL,
    fecha_creacion    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    fecha_expiracion  TIMESTAMPTZ  NOT NULL,
    intentos          SMALLINT     NOT NULL DEFAULT 0,
    fecha_uso         TIMESTAMPTZ,

    CONSTRAINT ck_token_tipo
        CHECK (tipo IN ('VERIFICAR_CORREO', 'RECUPERAR_PASSWORD')),
    CONSTRAINT ck_token_intentos
        CHECK (intentos BETWEEN 0 AND 5),
    CONSTRAINT ck_token_expiracion
        CHECK (fecha_expiracion > fecha_creacion)
);

CREATE INDEX ix_token_usuario_tipo ON token_verificacion (id_usuario, tipo);

COMMENT ON TABLE token_verificacion IS
    'Códigos de 6 dígitos (se guarda solo el hash). Vencen a los 15 minutos o tras 5 intentos.';


-- ---------------------------------------------------------------------
-- ETIQUETA_NFC: etiquetas NTAG213 identificadas por su UID de fábrica
-- ---------------------------------------------------------------------
CREATE TABLE etiqueta_nfc (
    uid                VARCHAR(14) PRIMARY KEY,
    tipo_chip          VARCHAR(20) NOT NULL DEFAULT 'NTAG213',
    estado             VARCHAR(15) NOT NULL DEFAULT 'DISPONIBLE',
    id_admin_registra  BIGINT      NOT NULL REFERENCES usuario (id_usuario),
    fecha_registro     TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- El UID de una NTAG213 tiene 7 bytes: 14 caracteres hexadecimales en mayúscula.
    CONSTRAINT ck_etiqueta_uid
        CHECK (uid ~ '^[0-9A-F]{14}$'),
    CONSTRAINT ck_etiqueta_estado
        CHECK (estado IN ('DISPONIBLE', 'ASIGNADA', 'EN_ALERTA', 'INACTIVA', 'PERDIDA'))
);

COMMENT ON TABLE etiqueta_nfc IS
    'Etiquetas NFC. EN_ALERTA se actualiza en la misma transacción que crea o cierra la alerta.';


-- ---------------------------------------------------------------------
-- VEHICULO: cada VMP físico. Cambiar de cicla = vehículo nuevo.
-- ---------------------------------------------------------------------
CREATE TABLE vehiculo (
    id_vehiculo      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_propietario   BIGINT       NOT NULL REFERENCES usuario (id_usuario),
    tipo             VARCHAR(25),
    marca            VARCHAR(50),
    color            VARCHAR(30),
    numero_serie     VARCHAR(50),
    descripcion      VARCHAR(255),
    foto_vehiculo    VARCHAR(500),
    estado_registro  VARCHAR(15)  NOT NULL DEFAULT 'PENDIENTE',
    estado_actual    VARCHAR(10)  NOT NULL DEFAULT 'FUERA',
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    fecha_registro   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    fecha_baja       TIMESTAMPTZ,

    CONSTRAINT ck_vehiculo_tipo
        CHECK (tipo IN ('BICICLETA', 'BICICLETA_ELECTRICA', 'MONOPATIN', 'MONOPATIN_ELECTRICO', 'OTRO')),
    CONSTRAINT ck_vehiculo_estado_registro
        CHECK (estado_registro IN ('PENDIENTE', 'COMPLETO')),
    CONSTRAINT ck_vehiculo_estado_actual
        CHECK (estado_actual IN ('DENTRO', 'FUERA')),
    CONSTRAINT ck_vehiculo_completo CHECK (
        estado_registro <> 'COMPLETO'
        OR (tipo IS NOT NULL AND marca IS NOT NULL AND color IS NOT NULL AND foto_vehiculo IS NOT NULL)
    ),
    CONSTRAINT ck_vehiculo_baja
        CHECK (activo OR fecha_baja IS NOT NULL)
);

CREATE INDEX ix_vehiculo_propietario ON vehiculo (id_propietario);


-- ---------------------------------------------------------------------
-- ASIGNACION_ETIQUETA: historial de qué etiqueta identificó a qué vehículo
-- ---------------------------------------------------------------------
CREATE TABLE asignacion_etiqueta (
    id_asignacion    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    uid              VARCHAR(14) NOT NULL REFERENCES etiqueta_nfc (uid),
    id_vehiculo      BIGINT      NOT NULL REFERENCES vehiculo (id_vehiculo),
    id_admin_asigna  BIGINT      NOT NULL REFERENCES usuario (id_usuario),
    fecha_inicio     TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_fin        TIMESTAMPTZ,
    motivo_fin       VARCHAR(20),

    CONSTRAINT ck_asignacion_motivo
        CHECK (motivo_fin IN ('CAMBIO_VEHICULO', 'ETIQUETA_PERDIDA', 'FRAUDE', 'BAJA')),
    -- Una asignación cerrada siempre dice por qué se cerró.
    CONSTRAINT ck_asignacion_cierre
        CHECK ((fecha_fin IS NULL) = (motivo_fin IS NULL)),
    CONSTRAINT ck_asignacion_fechas
        CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

-- Como máximo una asignación vigente por etiqueta y por vehículo.
CREATE UNIQUE INDEX ux_asignacion_vigente_etiqueta
    ON asignacion_etiqueta (uid) WHERE fecha_fin IS NULL;
CREATE UNIQUE INDEX ux_asignacion_vigente_vehiculo
    ON asignacion_etiqueta (id_vehiculo) WHERE fecha_fin IS NULL;


-- ---------------------------------------------------------------------
-- PORTERIA: Cra 25, Cra 27 y Calle 30
-- ---------------------------------------------------------------------
CREATE TABLE porteria (
    id_porteria  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       VARCHAR(50)  NOT NULL UNIQUE,
    ubicacion    VARCHAR(120),
    activa       BOOLEAN      NOT NULL DEFAULT TRUE
);


-- ---------------------------------------------------------------------
-- TURNO: qué vigilante, en qué portería y jornada, desde y hasta cuándo
-- ---------------------------------------------------------------------
CREATE TABLE turno (
    id_turno      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_vigilante  BIGINT      NOT NULL REFERENCES usuario (id_usuario),
    id_porteria   BIGINT      NOT NULL REFERENCES porteria (id_porteria),
    jornada       VARCHAR(10) NOT NULL,
    fecha_inicio  TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_fin     TIMESTAMPTZ,
    tipo_cierre   VARCHAR(15),

    CONSTRAINT ck_turno_jornada
        CHECK (jornada IN ('MANANA', 'TARDE', 'NOCHE')),
    CONSTRAINT ck_turno_tipo_cierre
        CHECK (tipo_cierre IN ('CIERRE_SESION', 'AUTOMATICO')),
    CONSTRAINT ck_turno_cierre
        CHECK ((fecha_fin IS NULL) = (tipo_cierre IS NULL)),
    CONSTRAINT ck_turno_fechas
        CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

-- Un vigilante solo puede tener un turno abierto.
CREATE UNIQUE INDEX ux_turno_abierto_vigilante
    ON turno (id_vigilante) WHERE fecha_fin IS NULL;


-- ---------------------------------------------------------------------
-- PRESTAMO: el estudiante presta su cicla a otra persona
-- ---------------------------------------------------------------------
CREATE TABLE prestamo (
    id_prestamo             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_vehiculo             BIGINT       NOT NULL REFERENCES vehiculo (id_vehiculo),
    id_usuario_registra     BIGINT       NOT NULL REFERENCES usuario (id_usuario),
    nombre_prestatario      VARCHAR(160) NOT NULL,
    celular_prestatario     VARCHAR(15)  NOT NULL,
    foto_prestatario        VARCHAR(500),
    declara_autorizacion    BOOLEAN      NOT NULL,
    fecha_inicio            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    fecha_fin_prevista      TIMESTAMPTZ  NOT NULL,
    fecha_fin               TIMESTAMPTZ,
    estado_prestamo         VARCHAR(12)  NOT NULL DEFAULT 'ACTIVO',
    fecha_eliminacion_foto  TIMESTAMPTZ,

    CONSTRAINT ck_prestamo_estado
        CHECK (estado_prestamo IN ('ACTIVO', 'FINALIZADO', 'VENCIDO')),
    CONSTRAINT ck_prestamo_autorizacion
        CHECK (declara_autorizacion),
    -- Máximo 7 días entre el inicio y el fin previsto.
    CONSTRAINT ck_prestamo_duracion
        CHECK (fecha_fin_prevista > fecha_inicio
               AND fecha_fin_prevista - fecha_inicio <= INTERVAL '7 days'),
    -- Activo = sin fecha de fin. Al vencer, el proceso programado pone fecha_fin = fecha_fin_prevista.
    CONSTRAINT ck_prestamo_fin
        CHECK ((estado_prestamo = 'ACTIVO') = (fecha_fin IS NULL)),
    CONSTRAINT ck_prestamo_foto_eliminada
        CHECK (fecha_eliminacion_foto IS NULL OR foto_prestatario IS NULL)
);

-- Solo un préstamo activo por vehículo.
CREATE UNIQUE INDEX ux_prestamo_activo_vehiculo
    ON prestamo (id_vehiculo) WHERE estado_prestamo = 'ACTIVO';


-- ---------------------------------------------------------------------
-- REGISTRO_ACCESO: cada entrada o salida. Núcleo de la trazabilidad.
-- ---------------------------------------------------------------------
CREATE TABLE registro_acceso (
    id_registro        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_turno           BIGINT      NOT NULL REFERENCES turno (id_turno),
    uid                VARCHAR(14) NOT NULL REFERENCES etiqueta_nfc (uid),
    id_vehiculo        BIGINT      NOT NULL REFERENCES vehiculo (id_vehiculo),
    id_prestamo        BIGINT      REFERENCES prestamo (id_prestamo),
    tipo_movimiento    VARCHAR(10) NOT NULL,
    fecha_hora         TIMESTAMPTZ NOT NULL DEFAULT now(),
    con_alerta_activa  BOOLEAN     NOT NULL DEFAULT FALSE,
    inconsistente      BOOLEAN     NOT NULL DEFAULT FALSE,
    observacion        VARCHAR(255),

    CONSTRAINT ck_registro_tipo
        CHECK (tipo_movimiento IN ('ENTRADA', 'SALIDA'))
);

-- Para el dashboard (horas pico, permanencia) y la trazabilidad por vehículo.
CREATE INDEX ix_registro_fecha_hora      ON registro_acceso (fecha_hora);
CREATE INDEX ix_registro_vehiculo_fecha  ON registro_acceso (id_vehiculo, fecha_hora);
CREATE INDEX ix_registro_turno           ON registro_acceso (id_turno);
CREATE INDEX ix_registro_uid             ON registro_acceso (uid);


-- ---------------------------------------------------------------------
-- LECTURA_INVALIDA: etiquetas no registradas, sin asignar, inactivas o perdidas
-- ---------------------------------------------------------------------
CREATE TABLE lectura_invalida (
    id_lectura  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_turno    BIGINT      NOT NULL REFERENCES turno (id_turno),
    uid_leido   VARCHAR(14) NOT NULL,
    motivo      VARCHAR(15) NOT NULL,
    fecha_hora  TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT ck_lectura_motivo
        CHECK (motivo IN ('NO_REGISTRADA', 'SIN_ASIGNAR', 'INACTIVA', 'PERDIDA'))
);

CREATE INDEX ix_lectura_fecha_hora ON lectura_invalida (fecha_hora);

COMMENT ON COLUMN lectura_invalida.uid_leido IS
    'Texto, sin llave foránea: puede ser una etiqueta que no existe en la base.';


-- ---------------------------------------------------------------------
-- ALERTA: la información no coincide con la persona o el vehículo
-- ---------------------------------------------------------------------
CREATE TABLE alerta (
    id_alerta                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    uid                       VARCHAR(14) NOT NULL REFERENCES etiqueta_nfc (uid),
    id_vehiculo               BIGINT      NOT NULL REFERENCES vehiculo (id_vehiculo),
    id_usuario_emite          BIGINT      NOT NULL REFERENCES usuario (id_usuario),
    id_turno                  BIGINT      REFERENCES turno (id_turno),
    tipo_discrepancia         VARCHAR(20) NOT NULL,
    gravedad                  VARCHAR(5)  NOT NULL,
    observacion               TEXT        NOT NULL,
    estado_alerta             VARCHAR(12) NOT NULL DEFAULT 'ABIERTA',
    id_admin_gestiona         BIGINT      REFERENCES usuario (id_usuario),
    id_estudiante_notificado  BIGINT      REFERENCES usuario (id_usuario),
    fecha_emision             TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_notificacion        TIMESTAMPTZ,
    fecha_cierre              TIMESTAMPTZ,
    nota_resolucion           TEXT,

    CONSTRAINT ck_alerta_tipo
        CHECK (tipo_discrepancia IN ('PERSONA', 'VEHICULO', 'PRESTAMO', 'OTRO')),
    CONSTRAINT ck_alerta_gravedad
        CHECK (gravedad IN ('LEVE', 'GRAVE')),
    CONSTRAINT ck_alerta_estado
        CHECK (estado_alerta IN ('ABIERTA', 'NOTIFICADA', 'RESUELTA', 'DESCARTADA')),
    CONSTRAINT ck_alerta_observacion
        CHECK (length(trim(observacion)) > 0),
    CONSTRAINT ck_alerta_notificada CHECK (
        estado_alerta <> 'NOTIFICADA'
        OR (id_estudiante_notificado IS NOT NULL AND fecha_notificacion IS NOT NULL)
    ),
    CONSTRAINT ck_alerta_cerrada CHECK (
        estado_alerta NOT IN ('RESUELTA', 'DESCARTADA')
        OR (fecha_cierre IS NOT NULL AND id_admin_gestiona IS NOT NULL
            AND nota_resolucion IS NOT NULL AND length(trim(nota_resolucion)) > 0)
    )
);

-- Solo una alerta abierta por vehículo.
CREATE UNIQUE INDEX ux_alerta_abierta_vehiculo
    ON alerta (id_vehiculo) WHERE estado_alerta IN ('ABIERTA', 'NOTIFICADA');
CREATE INDEX ix_alerta_estado ON alerta (estado_alerta);

COMMENT ON COLUMN alerta.id_turno IS
    'Turno en que la emitió el vigilante. Nulo si la emitió un administrador.';

-- Reglas que dependen del rol de otra fila (por ejemplo, que id_vigilante sea
-- de un VIGILANTE) no se pueden expresar con CHECK: las valida el backend.
