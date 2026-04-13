================================================================
  Biblioteca Universidad Regional de Boyacá
  SENA · Centro CIMM Boyacá · Programa ADSO · 2026
  Instructor: Osman Alonso Aranguren Escobar
================================================================

TECNOLOGÍAS
-----------
Java EE · Servlets · JSP · JDBC · MySQL 8 · Bootstrap 5
Arquitectura: MVC + DAO + Front Controller + Filter Chain
Chatbot: Tawk.to (integrado en todas las páginas)
Diseño: Tema galaxia/noche con búho animado CSS

ESTRUCTURA
----------
BibliotecaUniRegionalBoyaca/
├── sql/
│   └── bibliotecauniregionalboy.sql   ← EJECUTAR PRIMERO
├── src/main/java/co/biblioteca/uniboyaca/
│   ├── model/       Libro, Usuario, Autor, Categoria, Editorial, Prestamo, Multa
│   ├── util/        ConexionDB.java
│   ├── dao/         LibroDAO, UsuarioDAO, PrestamoDAO, MultaDAO, AutorDAO...
│   ├── servlet/     LoginServlet, DashboardServlet, LibroServlet,
│   │                PrestamoServlet, MultaServlet, UsuarioServlet
│   └── filter/      EncodingFilter, AutenticacionFilter
└── src/main/webapp/
    ├── inicio.jsp                     ← Página principal con búho animado
    ├── css/estilos.css                ← Tema galaxia completo
    ├── WEB-INF/vistas/
    │   ├── login.jsp                  ← Login tema noche/estrellas
    │   ├── dashboard.jsp              ← Panel de estadísticas
    │   ├── libroListado.jsp / libroFormulario.jsp
    │   ├── prestamoListado.jsp / prestamoFormulario.jsp / prestamoDevolucion.jsp
    │   ├── multaListado.jsp / multaFormulario.jsp
    │   ├── usuarioListado.jsp / usuarioFormulario.jsp
    │   └── error404.jsp / error500.jsp
└── pom.xml

PASOS PARA EJECUTAR
-------------------

1. CREAR LA BASE DE DATOS
   - Abrir MySQL Workbench
   - File → Open SQL Script → seleccionar sql/bibliotecauniregionalboy.sql
   - Ejecutar TODO el script (⚡ o Ctrl+Shift+Enter)
   - Verificar: SELECT COUNT(*) FROM libro; → debe dar 8

2. AJUSTAR CONTRASEÑA (si tu MySQL la tiene)
   - Abrir: src/main/java/co/biblioteca/uniboyaca/util/ConexionDB.java
   - Cambiar: private static final String CLAVE = "";
   - Por:     private static final String CLAVE = "tu_password_aqui";

3. ABRIR EN NETBEANS
   - File → Open Project → carpeta BibliotecaUniRegionalBoyaca
   - Maven descarga dependencias automáticamente
   - Tools → Servers → verificar Tomcat 8.5
   - Clean and Build (Shift+F11) → Run (F6)

4. ACCEDER
   URL: http://localhost:8080/BibliotecaUniRegionalBoyaca/

CREDENCIALES DE PRUEBA
----------------------
  Documento  Contraseña   Rol
  1004       admin123     ADMIN (acceso total)
  1001       biblo123     ESTUDIANTE
  1002       biblo123     DOCENTE

CHATBOT TAWK.TO (Investigación)
--------------------------------
1. Registrarse en https://www.tawk.to (gratis)
2. Crear propiedad "Biblioteca URB"
3. Copiar el ID (formato: XXXXXXXX/XXXXXXXX)
4. En todos los JSP, reemplazar:
   'YOUR_TAWK_PROPERTY_ID/YOUR_WIDGET_ID'
   por tu ID real

FUNCIONALIDADES CRUD
---------------------
Libros:    /libro?accion=nuevo|editar|eliminar|buscar
Préstamos: /prestamo?accion=nuevo|devolver|eliminar
Multas:    /multa?accion=nuevo|pagar|eliminar
Usuarios:  /usuario?accion=nuevo|editar|eliminar
Dashboard: /dashboard (estadísticas generales)

ELEMENTOS BD AVANZADOS (guía SENA punto 3)
-------------------------------------------
✓ 8 tablas con llaves primarias y foráneas
✓ 3 procedimientos almacenados (sp_registrar_prestamo,
  sp_devolver_libro, sp_generar_multa)
✓ 1 trigger de auditoría (trg_auditoria_multa)
✓ 3 vistas (vista_libros_autores, vista_prestamos_activos,
  vista_total_multas_usuario)
✓ Normalización 3FN aplicada
✓ Datos de prueba (8 libros, 7 usuarios, 3 préstamos, 1 multa)

================================================================
SENA · Centro CIMM Boyacá · ADSO 2026 · Tunja, Boyacá
================================================================
