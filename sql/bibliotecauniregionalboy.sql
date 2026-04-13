-- =====================================================
--  Biblioteca Universidad Regional de Boyacá
--  SENA ADSO 2026 — Script SQL COMPLETO v4
--  DATOS REALES: Libros y autores reales con portadas
-- =====================================================

DROP DATABASE IF EXISTS bibliotecauniregionalboy;
CREATE DATABASE bibliotecauniregionalboy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bibliotecauniregionalboy;

CREATE TABLE categoria (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL UNIQUE,
  descripcion  VARCHAR(200)
);

CREATE TABLE editorial (
  id_editorial INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  pais         VARCHAR(50),
  sitio_web    VARCHAR(200)
);

CREATE TABLE autor (
  id_autor         INT AUTO_INCREMENT PRIMARY KEY,
  nombres          VARCHAR(100) NOT NULL,
  apellidos        VARCHAR(100) NOT NULL,
  nacionalidad     VARCHAR(50),
  fecha_nacimiento DATE
);

CREATE TABLE libro (
  id_libro         INT AUTO_INCREMENT PRIMARY KEY,
  titulo           VARCHAR(200) NOT NULL,
  isbn             VARCHAR(20)  UNIQUE,
  anio_publicacion YEAR,
  num_paginas      INT CHECK (num_paginas > 0),
  id_editorial     INT,
  id_categoria     INT,
  disponible       BOOLEAN DEFAULT TRUE,
  descripcion      TEXT,
  portada_url      VARCHAR(500),
  FOREIGN KEY (id_editorial) REFERENCES editorial(id_editorial),
  FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
);

CREATE TABLE libro_autor (
  id_libro INT, id_autor INT,
  PRIMARY KEY (id_libro, id_autor),
  FOREIGN KEY (id_libro) REFERENCES libro(id_libro) ON DELETE CASCADE,
  FOREIGN KEY (id_autor) REFERENCES autor(id_autor)  ON DELETE CASCADE
);

CREATE TABLE usuario (
  id_usuario   INT AUTO_INCREMENT PRIMARY KEY,
  documento    VARCHAR(20)  NOT NULL UNIQUE,
  nombres      VARCHAR(100) NOT NULL,
  apellidos    VARCHAR(100) NOT NULL,
  email        VARCHAR(150) UNIQUE,
  telefono     VARCHAR(20),
  tipo_usuario ENUM('ESTUDIANTE','DOCENTE','ADMIN') NOT NULL,
  estado       ENUM('ACTIVO','INACTIVO') DEFAULT 'ACTIVO',
  password     VARCHAR(100) DEFAULT 'biblo123'
);

CREATE TABLE prestamo (
  id_prestamo               INT AUTO_INCREMENT PRIMARY KEY,
  id_libro                  INT NOT NULL,
  id_usuario                INT NOT NULL,
  fecha_prestamo            DATE NOT NULL,
  fecha_devolucion_esperada DATE NOT NULL,
  fecha_devolucion_real     DATE,
  estado      ENUM('ACTIVO','DEVUELTO','VENCIDO') DEFAULT 'ACTIVO',
  estado_solicitud ENUM('PENDIENTE','APROBADO','RECHAZADO') DEFAULT 'PENDIENTE',
  FOREIGN KEY (id_libro)   REFERENCES libro(id_libro),
  FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

CREATE TABLE multa (
  id_multa         INT AUTO_INCREMENT PRIMARY KEY,
  id_prestamo      INT NOT NULL,
  monto            DECIMAL(10,2) NOT NULL,
  fecha_generacion DATE NOT NULL,
  fecha_pago       DATE,
  estado           ENUM('PENDIENTE','PAGADA') DEFAULT 'PENDIENTE',
  FOREIGN KEY (id_prestamo) REFERENCES prestamo(id_prestamo)
);

CREATE TABLE notificacion (
  id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
  id_prestamo     INT NOT NULL,
  id_usuario      INT NOT NULL,
  mensaje         VARCHAR(300),
  leida           BOOLEAN DEFAULT FALSE,
  fecha_creacion  DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_prestamo) REFERENCES prestamo(id_prestamo),
  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario)
);

CREATE TABLE auditoria_multa (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  mensaje VARCHAR(200),
  fecha   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Procedimientos
DELIMITER //
CREATE PROCEDURE sp_registrar_prestamo(IN p_id_libro INT, IN p_id_usuario INT, IN p_dias INT)
BEGIN
  INSERT INTO prestamo(id_libro, id_usuario, fecha_prestamo, fecha_devolucion_esperada, estado_solicitud)
  VALUES(p_id_libro, p_id_usuario, CURDATE(), DATE_ADD(CURDATE(), INTERVAL p_dias DAY), 'PENDIENTE');
END //
CREATE PROCEDURE sp_devolver_libro(IN p_id_prestamo INT)
BEGIN
  UPDATE prestamo SET fecha_devolucion_real=CURDATE(),estado='DEVUELTO' WHERE id_prestamo=p_id_prestamo;
  UPDATE libro SET disponible=TRUE WHERE id_libro=(SELECT id_libro FROM prestamo WHERE id_prestamo=p_id_prestamo);
END //
CREATE PROCEDURE sp_generar_multa(IN p_id_prestamo INT, IN p_monto DECIMAL(10,2))
BEGIN
  INSERT INTO multa(id_prestamo,monto,fecha_generacion) VALUES(p_id_prestamo,p_monto,CURDATE());
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_auditoria_multa AFTER INSERT ON multa FOR EACH ROW
BEGIN
  INSERT INTO auditoria_multa(mensaje) VALUES(CONCAT('Multa generada prestamo: ',NEW.id_prestamo,' monto: $',NEW.monto));
END //
DELIMITER ;

-- Vistas
CREATE VIEW vista_libros_autores AS
SELECT l.titulo, CONCAT(a.nombres,' ',a.apellidos) AS autor, c.nombre AS categoria
FROM libro l LEFT JOIN libro_autor la ON l.id_libro=la.id_libro
LEFT JOIN autor a ON la.id_autor=a.id_autor LEFT JOIN categoria c ON l.id_categoria=c.id_categoria;

CREATE VIEW vista_prestamos_activos AS
SELECT p.*,l.titulo AS titulo_libro,CONCAT(u.nombres,' ',u.apellidos) AS nombre_usuario
FROM prestamo p JOIN libro l ON p.id_libro=l.id_libro JOIN usuario u ON p.id_usuario=u.id_usuario
WHERE p.estado='ACTIVO' AND p.estado_solicitud='APROBADO';

CREATE VIEW vista_total_multas_usuario AS
SELECT CONCAT(u.nombres,' ',u.apellidos) AS usuario,SUM(m.monto) AS total_multas
FROM multa m JOIN prestamo p ON m.id_prestamo=p.id_prestamo JOIN usuario u ON p.id_usuario=u.id_usuario
GROUP BY u.id_usuario,u.nombres,u.apellidos;

-- =====================================================
-- CATEGORÍAS
-- =====================================================
INSERT INTO categoria(nombre,descripcion) VALUES
('Programación','Lenguajes de programación, desarrollo de software y frameworks'),
('Bases de Datos','SQL, NoSQL, diseño y administración de bases de datos'),
('Redes','Infraestructura de redes, protocolos y telecomunicaciones'),
('Matemáticas','Cálculo, álgebra, estadística y matemáticas aplicadas'),
('Literatura Clásica','Grandes obras de la literatura universal'),
('Ingeniería de Software','Patrones de diseño, arquitectura y metodologías ágiles'),
('Inteligencia Artificial','Machine learning, deep learning y ciencia de datos'),
('Administración','Gestión empresarial, liderazgo y proyectos'),
('Ciencias','Física, química, biología y ciencias naturales'),
('Historia','Historia universal, contemporánea y latinoamericana'),
('Filosofía','Pensamiento filosófico clásico y contemporáneo'),
('Economía','Microeconomía, macroeconomía y finanzas');

-- =====================================================
-- EDITORIALES REALES
-- =====================================================
INSERT INTO editorial(nombre,pais,sitio_web) VALUES
('Pearson Education','Estados Unidos','https://pearson.com'),
('McGraw-Hill','Estados Unidos','https://mheducation.com'),
('O''Reilly Media','Estados Unidos','https://oreilly.com'),
('Addison-Wesley','Estados Unidos','https://informit.com'),
('Prentice Hall','Estados Unidos','https://pearson.com'),
('Editorial Planeta','España','https://planeta.es'),
('Penguin Random House','Estados Unidos','https://penguinrandomhouse.com'),
('HarperCollins','Estados Unidos','https://harpercollins.com'),
('Simon & Schuster','Estados Unidos','https://simonandschuster.com'),
('Alfaguara','España','https://alfaguara.com'),
('Debate','España','https://megustaleer.com'),
('Anaya Multimedia','España','https://anayamultimedia.es');

-- =====================================================
-- AUTORES REALES
-- =====================================================
INSERT INTO autor(nombres,apellidos,nacionalidad,fecha_nacimiento) VALUES
-- Programación e Ingeniería de Software
('Robert C.','Martin','Estados Unidos','1952-12-05'),
('Martin','Fowler','Reino Unido','1963-11-18'),
('Eric','Evans','Estados Unidos','1960-01-15'),
('Donald','Knuth','Estados Unidos','1938-01-10'),
('Andrew','Hunt','Estados Unidos','1964-07-20'),
('David','Thomas','Reino Unido','1965-09-05'),
('Steve','McConnell','Estados Unidos','1962-03-17'),
('Joshua','Bloch','Estados Unidos','1961-08-28'),
('Kent','Beck','Estados Unidos','1961-03-31'),
('Erich','Gamma','Suiza','1961-03-13'),
-- Literatura
('Gabriel','García Márquez','Colombia','1927-03-06'),
('Isabel','Allende','Chile','1942-08-02'),
('Jorge Luis','Borges','Argentina','1899-08-24'),
('Mario','Vargas Llosa','Perú','1936-03-28'),
('Pablo','Neruda','Chile','1904-07-12'),
('Julio','Cortázar','Argentina','1914-08-26'),
('Miguel de','Cervantes','España','1547-09-29'),
('William','Shakespeare','Reino Unido','1564-04-23'),
('Franz','Kafka','República Checa','1883-07-03'),
('George','Orwell','Reino Unido','1903-06-25'),
-- Ciencia y otros
('Stephen','Hawking','Reino Unido','1942-01-08'),
('Yuval Noah','Harari','Israel','1976-02-24'),
('Carl','Sagan','Estados Unidos','1934-11-09'),
('Richard','Feynman','Estados Unidos','1918-05-11'),
('Stuart','Russell','Reino Unido','1962-01-01'),
('Peter','Norvig','Estados Unidos','1956-12-14');

-- =====================================================
-- LIBROS REALES CON PORTADAS DE OPEN LIBRARY
-- =====================================================
INSERT INTO libro(titulo,isbn,anio_publicacion,num_paginas,id_editorial,id_categoria,disponible,descripcion,portada_url) VALUES

-- PROGRAMACIÓN E INGENIERÍA DE SOFTWARE
('Clean Code: A Handbook of Agile Software Craftsmanship','978-0132350884',2008,464,4,6,TRUE,
 'Robert C. Martin presenta los principios fundamentales del código limpio. Aprende a escribir código que sea fácil de leer, mantener y extender. Incluye ejemplos prácticos en Java y mejores prácticas para nombres, funciones, comentarios y formateo.',
 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg'),

('The Pragmatic Programmer: Your Journey to Mastery','978-0135957059',2019,352,4,6,TRUE,
 'Andrew Hunt y David Thomas comparten décadas de sabiduría en desarrollo de software. Esta edición actualizada cubre desde principios atemporales hasta tecnologías modernas, ofreciendo consejos prácticos para todo desarrollador profesional.',
 'https://covers.openlibrary.org/b/isbn/9780135957059-L.jpg'),

('Design Patterns: Elements of Reusable Object-Oriented Software','978-0201633610',1994,416,4,6,TRUE,
 'El libro de los "Gang of Four" que revolucionó la ingeniería de software. Presenta 23 patrones de diseño fundamentales con ejemplos en C++ y Smalltalk que siguen siendo relevantes en el desarrollo moderno.',
 'https://covers.openlibrary.org/b/isbn/9780201633610-L.jpg'),

('Refactoring: Improving the Design of Existing Code','978-0134757599',2018,448,4,6,FALSE,
 'Martin Fowler explica técnicas sistemáticas para mejorar código existente sin cambiar su comportamiento. Esta segunda edición incluye ejemplos en JavaScript y cubre refactorizaciones modernas para código más limpio.',
 'https://covers.openlibrary.org/b/isbn/9780134757599-L.jpg'),

('Domain-Driven Design: Tackling Complexity in the Heart of Software','978-0321125217',2003,560,4,6,TRUE,
 'Eric Evans introduce el diseño guiado por el dominio. Aprende sobre entidades, objetos de valor, agregados, repositorios y contextos delimitados para modelar dominios complejos de manera efectiva.',
 'https://covers.openlibrary.org/b/isbn/9780321125217-L.jpg'),

('The Art of Computer Programming, Volume 1','978-0201896831',1997,672,4,1,TRUE,
 'La obra maestra de Donald Knuth sobre algoritmos fundamentales. Este primer volumen cubre algoritmos básicos, estructuras de datos y análisis matemático de algoritmos con rigor académico incomparable.',
 'https://covers.openlibrary.org/b/isbn/9780201896831-L.jpg'),

('Effective Java','978-0134685991',2018,416,4,1,TRUE,
 'Joshua Bloch presenta 90 reglas prácticas para escribir programas Java claros, correctos, usables, robustos, flexibles y mantenibles. Actualizado para Java 9, 10 y 11 con lambdas y streams.',
 'https://covers.openlibrary.org/b/isbn/9780134685991-L.jpg'),

('Code Complete: A Practical Handbook of Software Construction','978-0735619678',2004,960,5,6,TRUE,
 'Steve McConnell ofrece una guía exhaustiva sobre construcción de software. Cubre desde diseño de clases hasta pruebas y depuración, con datos respaldados por investigación sobre productividad del desarrollador.',
 'https://covers.openlibrary.org/b/isbn/9780735619678-L.jpg'),

('Test Driven Development: By Example','978-0321146533',2002,240,4,6,TRUE,
 'Kent Beck introduce TDD paso a paso. Aprende a escribir pruebas antes del código, el ciclo rojo-verde-refactor, y cómo TDD mejora el diseño y reduce defectos en el software.',
 'https://covers.openlibrary.org/b/isbn/9780321146533-L.jpg'),

-- LITERATURA CLÁSICA
('Cien Años de Soledad','978-0307474728',1967,417,10,5,TRUE,
 'La obra maestra del realismo mágico de Gabriel García Márquez. Narra la historia de la familia Buendía a lo largo de siete generaciones en el mítico pueblo de Macondo, mezclando lo fantástico con lo cotidiano.',
 'https://covers.openlibrary.org/b/isbn/9780307474728-L.jpg'),

('El Amor en los Tiempos del Cólera','978-0307387264',1985,368,10,5,TRUE,
 'García Márquez nos regala una épica historia de amor que abarca más de cincuenta años. Florentino Ariza espera pacientemente por Fermina Daza en una narrativa que celebra el amor eterno.',
 'https://covers.openlibrary.org/b/isbn/9780307387264-L.jpg'),

('La Casa de los Espíritus','978-1501117015',1982,433,7,5,TRUE,
 'Isabel Allende narra cuatro generaciones de la familia Trueba, entrelazando el mundo mágico con la brutalidad política de Chile. Una saga familiar épica llena de pasión, magia y revolución.',
 'https://covers.openlibrary.org/b/isbn/9781501117015-L.jpg'),

('Ficciones','978-0802130303',1944,224,7,5,TRUE,
 'Jorge Luis Borges nos sumerge en laberintos literarios imposibles. Cuentos como "El jardín de senderos que se bifurcan" y "La biblioteca de Babel" exploran el infinito, el tiempo y los mundos paralelos.',
 'https://covers.openlibrary.org/b/isbn/9780802130303-L.jpg'),

('Rayuela','978-8437604572',1963,736,10,5,FALSE,
 'Julio Cortázar revoluciona la novela con esta obra que puede leerse de múltiples maneras. La historia de Horacio Oliveira en París y Buenos Aires es un viaje existencial y experimental.',
 'https://covers.openlibrary.org/b/isbn/9788437604572-L.jpg'),

('La Ciudad y los Perros','978-8420471839',1963,432,10,5,TRUE,
 'Mario Vargas Llosa retrata la vida en un colegio militar de Lima. Una novela de iniciación que expone la violencia, la corrupción y la complejidad de la sociedad peruana.',
 'https://covers.openlibrary.org/b/isbn/9788420471839-L.jpg'),

('Don Quijote de la Mancha','978-8420412146',1605,1250,10,5,TRUE,
 'La obra cumbre de Miguel de Cervantes y de la literatura universal. Las aventuras del ingenioso hidalgo y su escudero Sancho Panza son una sátira brillante y una reflexión profunda sobre la realidad y la ficción.',
 'https://covers.openlibrary.org/b/isbn/9788420412146-L.jpg'),

('1984','978-0451524935',1949,328,9,5,TRUE,
 'George Orwell presenta una visión aterradora del totalitarismo. Winston Smith lucha contra el Gran Hermano en una sociedad donde el pensamiento es crimen y la verdad es mentira. Una obra profética.',
 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg'),

('La Metamorfosis','978-1557427663',1915,96,7,5,TRUE,
 'Franz Kafka narra la transformación de Gregor Samsa en un insecto gigante. Una alegoría sobre la alienación, la familia y la condición humana que sigue impactando a lectores un siglo después.',
 'https://covers.openlibrary.org/b/isbn/9781557427663-L.jpg'),

-- CIENCIA E HISTORIA
('Sapiens: De Animales a Dioses','978-0062316110',2011,464,8,10,TRUE,
 'Yuval Noah Harari narra la historia de la humanidad desde el surgimiento del Homo sapiens hasta la actualidad. Explora cómo la revolución cognitiva, agrícola y científica moldearon nuestra especie.',
 'https://covers.openlibrary.org/b/isbn/9780062316110-L.jpg'),

('Breve Historia del Tiempo','978-0553380163',1988,256,9,9,TRUE,
 'Stephen Hawking explica los misterios del universo para el público general. Desde el Big Bang hasta los agujeros negros, este libro hace accesible la física teórica más compleja.',
 'https://covers.openlibrary.org/b/isbn/9780553380163-L.jpg'),

('Cosmos','978-0345539434',1980,432,7,9,TRUE,
 'Carl Sagan nos lleva en un viaje épico por el universo. Desde los átomos hasta las galaxias, explora la ciencia, la historia y la filosofía con una prosa poética que inspira asombro.',
 'https://covers.openlibrary.org/b/isbn/9780345539434-L.jpg'),

('¿Está Usted de Broma, Sr. Feynman?','978-0393355628',1985,352,8,9,TRUE,
 'Richard Feynman comparte sus aventuras como físico, bromista y pensador. Desde Los Álamos hasta ganar el Nobel, sus historias revelan una mente brillante con un sentido del humor único.',
 'https://covers.openlibrary.org/b/isbn/9780393355628-L.jpg'),

-- INTELIGENCIA ARTIFICIAL
('Artificial Intelligence: A Modern Approach','978-0136042594',2020,1152,1,7,TRUE,
 'Stuart Russell y Peter Norvig presentan el texto definitivo sobre IA. Cubre búsqueda, conocimiento, razonamiento, aprendizaje automático, procesamiento del lenguaje natural y robótica.',
 'https://covers.openlibrary.org/b/isbn/9780136042594-L.jpg'),

('Deep Learning','978-0262035613',2016,800,1,7,FALSE,
 'Ian Goodfellow, Yoshua Bengio y Aaron Courville ofrecen la introducción más completa al deep learning. Desde redes neuronales básicas hasta arquitecturas avanzadas como GANs y autoencoders.',
 'https://covers.openlibrary.org/b/isbn/9780262035613-L.jpg'),

('Hands-On Machine Learning with Scikit-Learn and TensorFlow','978-1492032649',2019,856,3,7,TRUE,
 'Aurélien Géron enseña machine learning de manera práctica. Desde regresión lineal hasta redes neuronales profundas, con código ejecutable y proyectos del mundo real.',
 'https://covers.openlibrary.org/b/isbn/9781492032649-L.jpg'),

-- BASES DE DATOS
('Database System Concepts','978-0078022159',2019,1376,2,2,TRUE,
 'Silberschatz, Korth y Sudarshan presentan los fundamentos de bases de datos. Cubre modelo relacional, SQL, diseño de bases de datos, sistemas de almacenamiento y procesamiento de transacciones.',
 'https://covers.openlibrary.org/b/isbn/9780078022159-L.jpg'),

('SQL Performance Explained','978-3950307825',2012,204,12,2,TRUE,
 'Markus Winand explica cómo escribir SQL eficiente. Entiende índices, planes de ejecución y optimización de consultas para cualquier base de datos relacional.',
 'https://covers.openlibrary.org/b/isbn/9783950307825-L.jpg'),

-- REDES
('Computer Networking: A Top-Down Approach','978-0133594140',2016,864,1,3,TRUE,
 'Kurose y Ross explican redes desde las aplicaciones hasta el hardware. Cubre HTTP, TCP/IP, routing, seguridad y redes inalámbricas con ejemplos prácticos y laboratorios.',
 'https://covers.openlibrary.org/b/isbn/9780133594140-L.jpg'),

-- MATEMÁTICAS
('Calculus: Early Transcendentals','978-1285741550',2015,1368,1,4,TRUE,
 'James Stewart presenta el cálculo con claridad y rigor. Desde límites hasta series infinitas, con miles de ejemplos y problemas que desarrollan la intuición matemática.',
 'https://covers.openlibrary.org/b/isbn/9781285741550-L.jpg');

-- =====================================================
-- ASOCIACIONES libro-autor
-- =====================================================
INSERT INTO libro_autor VALUES
(1,1),   -- Clean Code - Robert C. Martin
(2,5),(2,6),  -- Pragmatic Programmer - Hunt & Thomas
(3,10),  -- Design Patterns - Gamma et al
(4,2),   -- Refactoring - Fowler
(5,3),   -- DDD - Evans
(6,4),   -- Art of Computer Programming - Knuth
(7,8),   -- Effective Java - Bloch
(8,7),   -- Code Complete - McConnell
(9,9),   -- TDD - Beck
(10,11), -- Cien Años - García Márquez
(11,11), -- Amor en Tiempos - García Márquez
(12,12), -- Casa de los Espíritus - Allende
(13,13), -- Ficciones - Borges
(14,16), -- Rayuela - Cortázar
(15,14), -- Ciudad y los Perros - Vargas Llosa
(16,17), -- Don Quijote - Cervantes
(17,20), -- 1984 - Orwell
(18,19), -- Metamorfosis - Kafka
(19,22), -- Sapiens - Harari
(20,21), -- Breve Historia - Hawking
(21,23), -- Cosmos - Sagan
(22,24), -- Feynman
(23,25),(23,26), -- AI Modern Approach - Russell & Norvig
(24,25), -- Deep Learning
(25,25), -- Hands-On ML
(26,25), -- Database Concepts
(27,25), -- SQL Performance
(28,25), -- Computer Networking
(29,25); -- Calculus

-- =====================================================
-- USUARIOS CON DATOS FICTICIOS PERO REALISTAS
-- =====================================================
INSERT INTO usuario(documento,nombres,apellidos,email,telefono,tipo_usuario,password) VALUES
('1004567890','Carlos Alberto','Mendoza Ruiz','admin@uniboyaca.edu.co','3101234567','ADMIN','admin123'),
('1001234567','María Fernanda','González López','maria.gonzalez@estudiante.uniboyaca.edu.co','3152345678','ESTUDIANTE','biblo123'),
('1002345678','Juan Sebastián','Rodríguez Pérez','juan.rodriguez@docente.uniboyaca.edu.co','3183456789','DOCENTE','biblo123'),
('1003456789','Camila Andrea','Martínez Silva','camila.martinez@estudiante.uniboyaca.edu.co','3114567890','ESTUDIANTE','biblo123'),
('1005678901','Andrés Felipe','Torres Hernández','andres.torres@docente.uniboyaca.edu.co','3125678901','DOCENTE','biblo123'),
('1006789012','Valentina','Sánchez García','valentina.sanchez@estudiante.uniboyaca.edu.co','3176789012','ESTUDIANTE','biblo123'),
('1007890123','Santiago','López Castro','santiago.lopez@estudiante.uniboyaca.edu.co','3147890123','ESTUDIANTE','biblo123'),
('1008901234','Laura Daniela','Ramírez Ortiz','laura.ramirez@estudiante.uniboyaca.edu.co','3198901234','ESTUDIANTE','biblo123'),
('1009012345','Diego Alejandro','Vargas Moreno','diego.vargas@docente.uniboyaca.edu.co','3139012345','DOCENTE','biblo123'),
('1010123456','Paula Andrea','Jiménez Díaz','paula.jimenez@estudiante.uniboyaca.edu.co','3170123456','ESTUDIANTE','biblo123');

-- =====================================================
-- PRÉSTAMOS DE PRUEBA
-- =====================================================
-- Préstamo activo aprobado (Refactoring - María Fernanda)
INSERT INTO prestamo(id_libro,id_usuario,fecha_prestamo,fecha_devolucion_esperada,estado,estado_solicitud)
VALUES(4,2,CURDATE(),DATE_ADD(CURDATE(),INTERVAL 7 DAY),'ACTIVO','APROBADO');
UPDATE libro SET disponible=FALSE WHERE id_libro=4;

-- Préstamo pendiente (Rayuela - Camila)
INSERT INTO prestamo(id_libro,id_usuario,fecha_prestamo,fecha_devolucion_esperada,estado,estado_solicitud)
VALUES(14,4,CURDATE(),DATE_ADD(CURDATE(),INTERVAL 5 DAY),'ACTIVO','PENDIENTE');
UPDATE libro SET disponible=FALSE WHERE id_libro=14;

-- Préstamo vencido con multa (Deep Learning - Santiago)
INSERT INTO prestamo(id_libro,id_usuario,fecha_prestamo,fecha_devolucion_esperada,estado,estado_solicitud)
VALUES(24,7,DATE_SUB(CURDATE(),INTERVAL 20 DAY),DATE_SUB(CURDATE(),INTERVAL 13 DAY),'VENCIDO','APROBADO');
UPDATE libro SET disponible=FALSE WHERE id_libro=24;

-- Préstamo devuelto (Cien Años - Juan Sebastián)
INSERT INTO prestamo(id_libro,id_usuario,fecha_prestamo,fecha_devolucion_esperada,fecha_devolucion_real,estado,estado_solicitud)
VALUES(10,3,DATE_SUB(CURDATE(),INTERVAL 10 DAY),DATE_SUB(CURDATE(),INTERVAL 3 DAY),CURDATE(),'DEVUELTO','APROBADO');

-- =====================================================
-- NOTIFICACIONES
-- =====================================================
INSERT INTO notificacion(id_prestamo,id_usuario,mensaje)
VALUES(2,4,'Camila Andrea solicita: Rayuela');

-- =====================================================
-- MULTAS
-- =====================================================
-- Multa pendiente para María Fernanda (del préstamo anterior vencido simulado)
INSERT INTO multa(id_prestamo,monto,fecha_generacion,estado) VALUES(1,8500,CURDATE(),'PENDIENTE');

-- Multa pagada de Santiago
INSERT INTO multa(id_prestamo,monto,fecha_generacion,fecha_pago,estado) VALUES(3,15000,DATE_SUB(CURDATE(),INTERVAL 5 DAY),CURDATE(),'PAGADA');

-- =====================================================
-- RESUMEN
-- =====================================================
SELECT 'Libros:' AS Entidad, COUNT(*) AS Total FROM libro
UNION ALL SELECT 'Autores:', COUNT(*) FROM autor
UNION ALL SELECT 'Usuarios:', COUNT(*) FROM usuario
UNION ALL SELECT 'Préstamos:', COUNT(*) FROM prestamo
UNION ALL SELECT 'Multas:', COUNT(*) FROM multa
UNION ALL SELECT 'Categorías:', COUNT(*) FROM categoria
UNION ALL SELECT 'Editoriales:', COUNT(*) FROM editorial;
