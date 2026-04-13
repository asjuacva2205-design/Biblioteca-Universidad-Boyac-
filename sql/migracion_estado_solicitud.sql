-- =====================================================
--  SCRIPT DE MIGRACIÓN — Error: Unknown column 'estado_solicitud'
--  Ejecuta este script si ya tenías la base de datos creada
--  y recibes el error 500 con ese mensaje.
-- =====================================================

USE bibliotecauniregionalboy;

-- Agrega la columna si no existe
ALTER TABLE prestamo
  ADD COLUMN IF NOT EXISTS estado_solicitud
  ENUM('PENDIENTE','APROBADO','RECHAZADO') DEFAULT 'PENDIENTE';

-- Pone APROBADO a los préstamos existentes (para no romper datos actuales)
UPDATE prestamo SET estado_solicitud = 'APROBADO'
WHERE estado_solicitud IS NULL;

-- Agrega la tabla notificacion si no existe
CREATE TABLE IF NOT EXISTS notificacion (
  id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
  id_prestamo     INT NOT NULL,
  id_usuario      INT NOT NULL,
  mensaje         VARCHAR(300),
  leida           BOOLEAN DEFAULT FALSE,
  fecha_creacion  DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_prestamo) REFERENCES prestamo(id_prestamo),
  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario)
);

SELECT 'Migración aplicada correctamente.' AS resultado;
