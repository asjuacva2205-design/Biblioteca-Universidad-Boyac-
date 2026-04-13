-- =====================================================
--  MIGRACIÓN v3: portada_url y descripcion en libro
--  Ejecutar si ya tenías la BD y quieres actualizarla
--  sin borrar los datos existentes
-- =====================================================
USE bibliotecauniregionalboy;

ALTER TABLE libro
  ADD COLUMN IF NOT EXISTS descripcion TEXT,
  ADD COLUMN IF NOT EXISTS portada_url VARCHAR(500);

-- Actualizar libros existentes con portadas y descripciones
UPDATE libro SET
  descripcion = 'Guía completa para el desarrollo profesional con Java.',
  portada_url = 'https://covers.openlibrary.org/b/id/8091016-L.jpg'
WHERE id_libro=1;

UPDATE libro SET
  descripcion = 'Domina MySQL desde consultas básicas hasta optimización avanzada.',
  portada_url = 'https://covers.openlibrary.org/b/id/8231956-L.jpg'
WHERE id_libro=2;

UPDATE libro SET
  descripcion = 'Fundamentos de redes: TCP/IP, routing, switching y seguridad.',
  portada_url = 'https://covers.openlibrary.org/b/id/8739161-L.jpg'
WHERE id_libro=3;

UPDATE libro SET
  descripcion = 'Texto universitario de cálculo integral con aplicaciones prácticas.',
  portada_url = 'https://covers.openlibrary.org/b/id/6979861-L.jpg'
WHERE id_libro=4;

UPDATE libro SET
  descripcion = 'La obra maestra del realismo mágico de Gabriel García Márquez.',
  portada_url = 'https://covers.openlibrary.org/b/id/8221871-L.jpg'
WHERE id_libro=5;

UPDATE libro SET
  descripcion = 'Robert C. Martin enseña los principios del código limpio.',
  portada_url = 'https://covers.openlibrary.org/b/id/8091016-L.jpg'
WHERE id_libro=6;

UPDATE libro SET
  descripcion = 'Martin Fowler presenta técnicas de refactorización sistemática.',
  portada_url = 'https://covers.openlibrary.org/b/id/8231956-L.jpg'
WHERE id_libro=7;

UPDATE libro SET
  descripcion = 'Metodología completa para diseño de bases de datos relacionales.',
  portada_url = 'https://covers.openlibrary.org/b/id/8739161-L.jpg'
WHERE id_libro=8;

SELECT 'Migración v3 aplicada correctamente' AS resultado;
