-- 001_init_schema.sql
-- Esquema inicial de la base de datos para la plataforma Comunidad de Vecinos
-- Compatible con MariaDB LTS / MySQL 8.0

CREATE DATABASE IF NOT EXISTS appdb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE appdb;

-- 1. Comunidades (soporte multicomunidad)
CREATE TABLE IF NOT EXISTS comunidades (
  id_comunidad INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  slug VARCHAR(80) NOT NULL UNIQUE,
  direccion VARCHAR(200) NOT NULL,
  num_portales INT DEFAULT 1,
  num_viviendas INT DEFAULT 1,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Viviendas / pisos
CREATE TABLE IF NOT EXISTS viviendas (
  id_vivienda INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  portal VARCHAR(20) NOT NULL,
  piso_puerta VARCHAR(20) NOT NULL,
  num_personas INT NOT NULL DEFAULT 1,
  UNIQUE KEY uq_vivienda_comunidad (id_comunidad, portal, piso_puerta),
  CONSTRAINT fk_vivienda_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. Usuarios y roles (vecino, presidente, administrador)
CREATE TABLE IF NOT EXISTS usuarios (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_vivienda INT NULL,
  nombre VARCHAR(100) NOT NULL,
  apellidos VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  rol ENUM('vecino', 'presidente', 'administrador') NOT NULL DEFAULT 'vecino',
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuario_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_usuario_vivienda
    FOREIGN KEY (id_vivienda) REFERENCES viviendas(id_vivienda)
    ON DELETE SET NULL
) ENGINE=InnoDB;

-- 4. Historial de rotación de presidencia
CREATE TABLE IF NOT EXISTS historial_presidencia (
  id_historial INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_usuario INT NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NULL,
  asignado_por INT NOT NULL,
  CONSTRAINT fk_hist_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_hist_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE,
  CONSTRAINT fk_hist_admin
    FOREIGN KEY (asignado_por) REFERENCES usuarios(id_usuario)
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. Zonas comunes reservables (pádel, piscina, sala social)
CREATE TABLE IF NOT EXISTS zonas_comunes (
  id_zona INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  nombre VARCHAR(80) NOT NULL,
  descripcion VARCHAR(255) NULL,
  activa TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_zona_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. Reservas por franjas horarias (evita solapamientos con UNIQUE)
CREATE TABLE IF NOT EXISTS reservas (
  id_reserva INT AUTO_INCREMENT PRIMARY KEY,
  id_zona INT NOT NULL,
  id_vivienda INT NOT NULL,
  id_usuario INT NOT NULL,
  fecha DATE NOT NULL,
  hora_inicio TIME NOT NULL,
  hora_fin TIME NOT NULL,
  estado ENUM('confirmada', 'cancelada') NOT NULL DEFAULT 'confirmada',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_reserva_franja (id_zona, fecha, hora_inicio, estado),
  CONSTRAINT fk_reserva_zona
    FOREIGN KEY (id_zona) REFERENCES zonas_comunes(id_zona)
    ON DELETE CASCADE,
  CONSTRAINT fk_reserva_vivienda
    FOREIGN KEY (id_vivienda) REFERENCES viviendas(id_vivienda)
    ON DELETE CASCADE,
  CONSTRAINT fk_reserva_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 7. Partes de incidencias (solo texto)
CREATE TABLE IF NOT EXISTS incidencias (
  id_incidencia INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_usuario INT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  descripcion TEXT NOT NULL,
  ubicacion VARCHAR(100) NOT NULL,
  estado ENUM('abierta', 'en_proceso', 'resuelta') NOT NULL DEFAULT 'abierta',
  respuesta_gestor TEXT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_incidencia_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_incidencia_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8. Tablón de anuncios (públicos para externos e internos para vecinos)
CREATE TABLE IF NOT EXISTS anuncios (
  id_anuncio INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_autor INT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  contenido TEXT NOT NULL,
  visibilidad ENUM('publico', 'interno') NOT NULL DEFAULT 'interno',
  fecha_publicacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_anuncio_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_anuncio_autor
    FOREIGN KEY (id_autor) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 9. Aviso de reuniones
CREATE TABLE IF NOT EXISTS reuniones (
  id_reunion INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_autor INT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  fecha_hora DATETIME NOT NULL,
  lugar VARCHAR(150) NOT NULL,
  orden_del_dia TEXT NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reunion_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_reunion_autor
    FOREIGN KEY (id_autor) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 10. Documentos clave (actas, facturas, presupuestos, normativa en PDF)
CREATE TABLE IF NOT EXISTS documentos (
  id_documento INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  id_autor INT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  categoria ENUM('acta', 'factura', 'presupuesto', 'normativa') NOT NULL,
  ruta_pdf VARCHAR(255) NOT NULL,
  fecha_subida TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_documento_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE,
  CONSTRAINT fk_documento_autor
    FOREIGN KEY (id_autor) REFERENCES usuarios(id_usuario)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 11. Zona de contactos útiles
CREATE TABLE IF NOT EXISTS contactos (
  id_contacto INT AUTO_INCREMENT PRIMARY KEY,
  id_comunidad INT NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  cargo VARCHAR(80) NOT NULL,
  telefono VARCHAR(30) NULL,
  email VARCHAR(150) NULL,
  CONSTRAINT fk_contacto_comunidad
    FOREIGN KEY (id_comunidad) REFERENCES comunidades(id_comunidad)
    ON DELETE CASCADE
) ENGINE=InnoDB;
