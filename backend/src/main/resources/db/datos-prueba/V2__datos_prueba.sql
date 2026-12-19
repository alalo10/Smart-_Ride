-- =====================================================================
-- Smart Ride UIS · V2__datos_prueba.sql · SOLO PARA DESARROLLO Y PRUEBAS
--
-- Datos ficticios para que la app, la web y el dashboard tengan con qué
-- trabajar. Ningún nombre, documento ni correo corresponde a una persona real.
-- Las fechas se calculan desde el momento en que se ejecuta el script,
-- así siempre hay movimientos de los últimos 7 días.
--
-- Contraseña de TODOS los usuarios de prueba:  SmartRide2026*
--   Administrador:  admin
--   Vigilantes:     vig.cra25.m  vig.cra25.t  vig.cra27.m  vig.cra27.t
--                   vig.calle30.m  vig.calle30.t   (m = mañana, t = tarde)
--   Estudiantes:    2210001 a 2210005 (completos), 2210006 (pre-registrado)
--
-- Nunca debe cargarse en un despliegue con datos reales.
-- =====================================================================


-- ---------------------------------------------------------------------
-- Porterías
-- ---------------------------------------------------------------------
INSERT INTO porteria (nombre, ubicacion) VALUES
    ('Carrera 25', 'Portería de la Carrera 25'),
    ('Carrera 27', 'Portería de la Carrera 27'),
    ('Calle 30',   'Portería de la Calle 30');

-- ---------------------------------------------------------------------
-- Administrador y vigilantes
-- ---------------------------------------------------------------------
INSERT INTO usuario (rol, nombre_usuario, password_hash, nombres, apellidos, estado_perfil,
                     autoriza_tratamiento_datos, fecha_autorizacion)
VALUES ('ADMINISTRADOR', 'admin', '$2a$10$irvbPFyvmMD4KT3AB4YUhuc7XhqNawe5OsRESk/LBaJplVIy.rz4.',
        'Admin', 'Prueba', 'COMPLETO', TRUE, now());

INSERT INTO usuario (rol, nombre_usuario, password_hash, nombres, apellidos, estado_perfil,
                     autoriza_tratamiento_datos, fecha_autorizacion, id_usuario_crea)
SELECT 'VIGILANTE', v.usuario, '$2a$10$irvbPFyvmMD4KT3AB4YUhuc7XhqNawe5OsRESk/LBaJplVIy.rz4.',
       v.nombres, v.apellidos, 'COMPLETO', TRUE, now(),
       (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin')
FROM (VALUES
    ('vig.cra25.m',   'Vigilante', 'Cra25 Mañana'),
    ('vig.cra25.t',   'Vigilante', 'Cra25 Tarde'),
    ('vig.cra27.m',   'Vigilante', 'Cra27 Mañana'),
    ('vig.cra27.t',   'Vigilante', 'Cra27 Tarde'),
    ('vig.calle30.m', 'Vigilante', 'Calle30 Mañana'),
    ('vig.calle30.t', 'Vigilante', 'Calle30 Tarde')
) AS v (usuario, nombres, apellidos);

-- ---------------------------------------------------------------------
-- Estudiantes: 5 con registro completo y 1 pre-registrado
-- ---------------------------------------------------------------------
INSERT INTO usuario (rol, codigo_estudiantil, password_hash, tipo_documento, documento, nombres,
                     apellidos, genero, fecha_nacimiento, celular, correo_institucional,
                     correo_verificado, foto_persona, estado_perfil, autoriza_tratamiento_datos,
                     fecha_autorizacion, id_usuario_crea)
SELECT 'ESTUDIANTE', e.codigo, '$2a$10$irvbPFyvmMD4KT3AB4YUhuc7XhqNawe5OsRESk/LBaJplVIy.rz4.',
       'CC', e.documento, e.nombres, e.apellidos, e.genero, e.nacimiento::date, e.celular,
       'estudiante' || right(e.codigo, 1) || '.prueba@correo.uis.edu.co', TRUE,
       'usuarios/' || e.codigo || '/foto.jpg', 'COMPLETO', TRUE, now() - INTERVAL '30 days',
       (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin')
FROM (VALUES
    ('2210001', '1000000001', 'Laura',   'Prueba Uno',    'FEMENINO',  '2003-03-14', '3000000001'),
    ('2210002', '1000000002', 'Andrés',  'Prueba Dos',    'MASCULINO', '2002-08-22', '3000000002'),
    ('2210003', '1000000003', 'María',   'Prueba Tres',   'FEMENINO',  '2004-01-09', '3000000003'),
    ('2210004', '1000000004', 'Santiago','Prueba Cuatro', 'MASCULINO', '2001-11-30', '3000000004'),
    ('2210005', '1000000005', 'Daniela', 'Prueba Cinco',  'FEMENINO',  '2003-06-18', '3000000005')
) AS e (codigo, documento, nombres, apellidos, genero, nacimiento, celular);

-- Pre-registro: el administrador escribe código, nombres y apellidos; el resto lo completa el estudiante.
INSERT INTO usuario (rol, codigo_estudiantil, nombres, apellidos, id_usuario_crea)
VALUES ('ESTUDIANTE', '2210006', 'Camilo', 'Prueba Seis',
        (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'));

-- ---------------------------------------------------------------------
-- Etiquetas NFC (UID ficticios de 14 caracteres hexadecimales)
-- ---------------------------------------------------------------------
INSERT INTO etiqueta_nfc (uid, estado, id_admin_registra, fecha_registro)
SELECT t.uid, t.estado, (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'),
       now() - INTERVAL '30 days'
FROM (VALUES
    ('04A10000000001', 'ASIGNADA'),
    ('04A10000000002', 'ASIGNADA'),
    ('04A10000000003', 'ASIGNADA'),   -- pasa a EN_ALERTA más abajo
    ('04A10000000004', 'PERDIDA'),    -- se perdió y se reemplazó por la 05
    ('04A10000000005', 'ASIGNADA'),
    ('04A10000000006', 'ASIGNADA'),
    ('04A10000000007', 'ASIGNADA'),
    ('04A10000000008', 'ASIGNADA'),
    ('04A10000000009', 'DISPONIBLE')  -- lista para asignar
) AS t (uid, estado);

-- ---------------------------------------------------------------------
-- Vehículos: 6 completos (Laura tiene dos) y 1 pendiente del pre-registrado
-- ---------------------------------------------------------------------
INSERT INTO vehiculo (id_propietario, tipo, marca, color, numero_serie, descripcion, foto_vehiculo,
                      estado_registro, fecha_registro)
SELECT u.id_usuario, v.tipo, v.marca, v.color, v.serie, v.descripcion,
       'vehiculos/' || v.codigo || '-' || v.n || '/foto.jpg', 'COMPLETO', now() - INTERVAL '30 days'
FROM (VALUES
    ('2210001', 1, 'BICICLETA',            'GW',      'Rojo',   'SN-0001', 'Rin 29, canasta negra'),
    ('2210002', 1, 'BICICLETA_ELECTRICA',  'Specialized', 'Negro', 'SN-0002', 'Batería en el marco'),
    ('2210003', 1, 'MONOPATIN_ELECTRICO',  'Xiaomi',  'Gris',   'SN-0003', 'Calcomanía UIS en la base'),
    ('2210004', 1, 'BICICLETA',            'Trek',    'Azul',   'SN-0004', 'Guardabarros amarillos'),
    ('2210005', 1, 'BICICLETA',            'Optimus', 'Blanco', 'SN-0005', 'Sillín café'),
    ('2210001', 2, 'MONOPATIN',            'Oxelo',   'Verde',  NULL,      'Monopatín plegable')
) AS v (codigo, n, tipo, marca, color, serie, descripcion)
JOIN usuario u ON u.codigo_estudiantil = v.codigo;

INSERT INTO vehiculo (id_propietario)
SELECT id_usuario FROM usuario WHERE codigo_estudiantil = '2210006';

-- ---------------------------------------------------------------------
-- Asignaciones de etiquetas (incluye una etiqueta perdida y su reemplazo)
-- ---------------------------------------------------------------------
INSERT INTO asignacion_etiqueta (uid, id_vehiculo, id_admin_asigna, fecha_inicio, fecha_fin, motivo_fin)
SELECT a.uid, ve.id_vehiculo, (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'),
       now() - a.desde, CASE WHEN a.hasta IS NULL THEN NULL ELSE now() - a.hasta END, a.motivo
FROM (VALUES
    ('04A10000000001', 'vehiculos/2210001-1/foto.jpg', INTERVAL '30 days', NULL::interval, NULL),
    ('04A10000000002', 'vehiculos/2210002-1/foto.jpg', INTERVAL '30 days', NULL, NULL),
    ('04A10000000003', 'vehiculos/2210003-1/foto.jpg', INTERVAL '30 days', NULL, NULL),
    ('04A10000000004', 'vehiculos/2210004-1/foto.jpg', INTERVAL '30 days', INTERVAL '10 days', 'ETIQUETA_PERDIDA'),
    ('04A10000000005', 'vehiculos/2210004-1/foto.jpg', INTERVAL '10 days', NULL, NULL),
    ('04A10000000006', 'vehiculos/2210005-1/foto.jpg', INTERVAL '30 days', NULL, NULL),
    ('04A10000000007', 'vehiculos/2210001-2/foto.jpg', INTERVAL '20 days', NULL, NULL)
) AS a (uid, foto, desde, hasta, motivo)
JOIN vehiculo ve ON ve.foto_vehiculo = a.foto;

INSERT INTO asignacion_etiqueta (uid, id_vehiculo, id_admin_asigna, fecha_inicio)
SELECT '04A10000000008', ve.id_vehiculo, (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'),
       now() - INTERVAL '1 day'
FROM vehiculo ve JOIN usuario u ON u.id_usuario = ve.id_propietario
WHERE u.codigo_estudiantil = '2210006';

-- ---------------------------------------------------------------------
-- Últimos 7 días (sin domingos): turnos de mañana y tarde en cada
-- portería, y una entrada y una salida por vehículo y día (85 % de los días)
-- ---------------------------------------------------------------------
DO $$
DECLARE
    zona       CONSTANT text := 'America/Bogota';
    d          date;
    p          record;
    v          record;
    t_in       timestamptz;
    t_out      timestamptz;
    p_in       bigint;
    p_out      bigint;
BEGIN
    PERFORM setseed(0.42);   -- mismos datos "aleatorios" cada vez

    FOR d IN SELECT generate_series(current_date - 7, current_date - 1, INTERVAL '1 day')::date LOOP
        CONTINUE WHEN extract(isodow FROM d) = 7;

        FOR p IN
            SELECT po.id_porteria, m.clave
            FROM porteria po
            JOIN (VALUES ('Carrera 25', 'cra25'), ('Carrera 27', 'cra27'), ('Calle 30', 'calle30'))
                 AS m (nombre, clave) ON m.nombre = po.nombre
        LOOP
            INSERT INTO turno (id_vigilante, id_porteria, jornada, fecha_inicio, fecha_fin, tipo_cierre)
            SELECT u.id_usuario, p.id_porteria, j.jornada,
                   (d + j.inicio) AT TIME ZONE zona, (d + j.fin) AT TIME ZONE zona, 'CIERRE_SESION'
            FROM (VALUES ('MANANA', 'm', TIME '06:00', TIME '14:00'),
                         ('TARDE',  't', TIME '14:00', TIME '22:00')) AS j (jornada, sufijo, inicio, fin)
            JOIN usuario u ON u.nombre_usuario = 'vig.' || p.clave || '.' || j.sufijo;
        END LOOP;

        FOR v IN
            SELECT ve.id_vehiculo, a.uid
            FROM vehiculo ve
            JOIN asignacion_etiqueta a ON a.id_vehiculo = ve.id_vehiculo AND a.fecha_fin IS NULL
            WHERE ve.estado_registro = 'COMPLETO' AND ve.activo
            ORDER BY ve.id_vehiculo
        LOOP
            CONTINUE WHEN random() < 0.15;

            t_in  := (d + TIME '06:30' + random() * INTERVAL '3 hours 30 minutes') AT TIME ZONE zona;
            t_out := (d + TIME '11:30' + random() * INTERVAL '9 hours') AT TIME ZONE zona;
            SELECT id_porteria INTO p_in  FROM porteria ORDER BY random() LIMIT 1;
            SELECT id_porteria INTO p_out FROM porteria ORDER BY random() LIMIT 1;

            INSERT INTO registro_acceso (id_turno, uid, id_vehiculo, tipo_movimiento, fecha_hora)
            SELECT t.id_turno, v.uid, v.id_vehiculo, 'ENTRADA', t_in
            FROM turno t
            WHERE t.id_porteria = p_in AND t.fecha_inicio <= t_in AND t.fecha_fin > t_in;

            INSERT INTO registro_acceso (id_turno, uid, id_vehiculo, tipo_movimiento, fecha_hora)
            SELECT t.id_turno, v.uid, v.id_vehiculo, 'SALIDA', t_out
            FROM turno t
            WHERE t.id_porteria = p_out AND t.fecha_inicio <= t_out AND t.fecha_fin > t_out;
        END LOOP;
    END LOOP;
END $$;

-- Un movimiento inconsistente: segunda ENTRADA sin salida previa (Daniela, hace 2 días a mediodía)
INSERT INTO registro_acceso (id_turno, uid, id_vehiculo, tipo_movimiento, fecha_hora, inconsistente, observacion)
SELECT t.id_turno, '04A10000000006', a.id_vehiculo, 'ENTRADA',
       ((current_date - 2) + TIME '12:00') AT TIME ZONE 'America/Bogota', TRUE,
       'Ya figuraba dentro: probablemente no se marcó la salida'
FROM turno t
JOIN porteria po ON po.id_porteria = t.id_porteria AND po.nombre = 'Calle 30'
JOIN asignacion_etiqueta a ON a.uid = '04A10000000006' AND a.fecha_fin IS NULL
WHERE t.fecha_inicio <= ((current_date - 2) + TIME '12:00') AT TIME ZONE 'America/Bogota'
  AND t.fecha_fin    >  ((current_date - 2) + TIME '12:00') AT TIME ZONE 'America/Bogota';

-- Todos los vehículos terminaron el último día con una salida
UPDATE vehiculo SET estado_actual = 'FUERA';

-- ---------------------------------------------------------------------
-- Préstamos: uno finalizado hace 3 días y uno activo ahora
-- ---------------------------------------------------------------------
INSERT INTO prestamo (id_vehiculo, id_usuario_registra, nombre_prestatario, celular_prestatario,
                      foto_prestatario, declara_autorizacion, fecha_inicio, fecha_fin_prevista,
                      fecha_fin, estado_prestamo)
SELECT a.id_vehiculo, ve.id_propietario, 'Persona Prestataria Uno', '3100000001',
       'prestamos/' || a.id_vehiculo || '/prestatario.jpg', TRUE,
       ((current_date - 3) + TIME '06:00') AT TIME ZONE 'America/Bogota',
       ((current_date - 3) + TIME '22:00') AT TIME ZONE 'America/Bogota',
       ((current_date - 3) + TIME '21:30') AT TIME ZONE 'America/Bogota', 'FINALIZADO'
FROM asignacion_etiqueta a JOIN vehiculo ve ON ve.id_vehiculo = a.id_vehiculo
WHERE a.uid = '04A10000000001' AND a.fecha_fin IS NULL;

-- Los movimientos de ese día quedan respaldados por el préstamo
UPDATE registro_acceso r SET id_prestamo = p.id_prestamo
FROM prestamo p
WHERE p.estado_prestamo = 'FINALIZADO' AND r.id_vehiculo = p.id_vehiculo
  AND r.fecha_hora BETWEEN p.fecha_inicio AND p.fecha_fin;

INSERT INTO prestamo (id_vehiculo, id_usuario_registra, nombre_prestatario, celular_prestatario,
                      foto_prestatario, declara_autorizacion, fecha_inicio, fecha_fin_prevista)
SELECT a.id_vehiculo, ve.id_propietario, 'Persona Prestataria Dos', '3100000002',
       'prestamos/' || a.id_vehiculo || '/prestatario.jpg', TRUE, now(), now() + INTERVAL '6 hours'
FROM asignacion_etiqueta a JOIN vehiculo ve ON ve.id_vehiculo = a.id_vehiculo
WHERE a.uid = '04A10000000002' AND a.fecha_fin IS NULL;

-- ---------------------------------------------------------------------
-- Alertas: una resuelta hace 4 días y una abierta ahora
-- ---------------------------------------------------------------------
INSERT INTO alerta (uid, id_vehiculo, id_usuario_emite, id_turno, tipo_discrepancia, gravedad,
                    observacion, estado_alerta, id_admin_gestiona, id_estudiante_notificado,
                    fecha_emision, fecha_notificacion, fecha_cierre, nota_resolucion)
SELECT '04A10000000002', a.id_vehiculo, t.id_vigilante, t.id_turno, 'PERSONA', 'LEVE',
       'La persona que trae la bicicleta no coincide con la foto del propietario', 'RESUELTA',
       (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'), ve.id_propietario,
       t.fecha_inicio + INTERVAL '2 hours', t.fecha_inicio + INTERVAL '3 hours',
       t.fecha_inicio + INTERVAL '5 hours',
       'El propietario confirmó que era su hermano. Se le recordó registrar el préstamo en la app.'
FROM asignacion_etiqueta a
JOIN vehiculo ve ON ve.id_vehiculo = a.id_vehiculo
JOIN turno t ON t.jornada = 'MANANA'
            AND t.fecha_inicio = ((current_date - 4) + TIME '06:00') AT TIME ZONE 'America/Bogota'
JOIN porteria po ON po.id_porteria = t.id_porteria AND po.nombre = 'Carrera 27'
WHERE a.uid = '04A10000000002' AND a.fecha_fin IS NULL;

INSERT INTO alerta (uid, id_vehiculo, id_usuario_emite, tipo_discrepancia, gravedad, observacion,
                    fecha_emision)
SELECT '04A10000000003', a.id_vehiculo, (SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'),
       'VEHICULO', 'GRAVE', 'Se reportó que el color del monopatín no coincide con el registrado',
       now() - INTERVAL '2 hours'
FROM asignacion_etiqueta a
WHERE a.uid = '04A10000000003' AND a.fecha_fin IS NULL;

UPDATE etiqueta_nfc SET estado = 'EN_ALERTA' WHERE uid = '04A10000000003';

-- ---------------------------------------------------------------------
-- Lecturas inválidas de ayer en la Carrera 25
-- ---------------------------------------------------------------------
INSERT INTO lectura_invalida (id_turno, uid_leido, motivo, fecha_hora)
SELECT t.id_turno, l.uid, l.motivo, t.fecha_inicio + l.despues
FROM (VALUES ('04FFFFFFFFFF01', 'NO_REGISTRADA', INTERVAL '1 hour'),
             ('04A10000000004', 'PERDIDA',       INTERVAL '3 hours'),
             ('04A10000000009', 'SIN_ASIGNAR',   INTERVAL '5 hours')) AS l (uid, motivo, despues)
JOIN turno t ON t.jornada = 'MANANA'
JOIN porteria po ON po.id_porteria = t.id_porteria AND po.nombre = 'Carrera 25'
WHERE t.fecha_inicio = (
    SELECT max(t2.fecha_inicio) FROM turno t2
    WHERE t2.id_porteria = po.id_porteria AND t2.jornada = 'MANANA');
