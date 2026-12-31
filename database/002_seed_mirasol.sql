-- 002_seed_mirasol.sql
-- Datos iniciales de prueba para la Comunidad de Vecinos Mirasol

USE appdb;

INSERT IGNORE INTO comunidades (id_comunidad, nombre, slug, direccion, num_portales, num_viviendas)
VALUES (1, 'Comunidad de Vecinos Mirasol', 'mirasol', 'Calle Mirasol 1-3, Talavera de la Reina', 3, 48);

INSERT IGNORE INTO viviendas (id_vivienda, id_comunidad, portal, piso_puerta, num_personas) VALUES
(1, 1, 'Portal 1', '1º A', 3),
(2, 1, 'Portal 1', '1º B', 2),
(3, 1, 'Portal 2', '2º A', 4);

INSERT IGNORE INTO usuarios (id_usuario, id_comunidad, id_vivienda, nombre, apellidos, email, password_hash, rol) VALUES
(1, 1, NULL, 'Carlos', 'Administrador', 'admin@mirasol.local', '$2y$10$demoHashAdminNoUsarEnProduccion000000000000000000000', 'administrador'),
(2, 1, 1, 'Alejandro', 'Romero', 'presidente@mirasol.local', '$2y$10$demoHashPresiNoUsarEnProduccion000000000000000000000', 'presidente'),
(3, 1, 2, 'Alejandro', 'Alcover', 'vecino@mirasol.local', '$2y$10$demoHashVecinoNoUsarEnProduccion00000000000000000000', 'vecino');

INSERT IGNORE INTO zonas_comunes (id_zona, id_comunidad, nombre, descripcion) VALUES
(1, 1, 'Pista de pádel', 'Reserva por franjas de 1 hora'),
(2, 1, 'Piscina', 'Reserva de turno en temporada de verano'),
(3, 1, 'Sala social', 'Sala polivalente para reuniones o eventos vecinales');

INSERT IGNORE INTO anuncios (id_anuncio, id_comunidad, id_autor, titulo, contenido, visibilidad) VALUES
(1, 1, 2, 'Bienvenidos a la plataforma de Mirasol', 'Aviso público de inauguración del portal digital de la comunidad.', 'publico'),
(2, 1, 2, 'Revisión de garaje este viernes', 'Aviso interno para propietarios: mantenimiento de la puerta automática de 10:00 a 12:00.', 'interno');

INSERT IGNORE INTO contactos (id_contacto, id_comunidad, nombre, cargo, telefono, email) VALUES
(1, 1, 'Alejandro Romero', 'Presidente', '600000001', 'presidente@mirasol.local'),
(2, 1, 'Administración Fincas Tajo', 'Administrador de fincas', '925000002', 'admin@mirasol.local'),
(3, 1, 'Mantenimiento 24h', 'Averías urgentes', '900123456', NULL);
