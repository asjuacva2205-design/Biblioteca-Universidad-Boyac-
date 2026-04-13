<%@ page import="co.biblioteca.uniboyaca.model.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    Autor a = (Autor) request.getAttribute("autor");
    Boolean modoEdic = (Boolean) request.getAttribute("modoEdicion");
    boolean esEdit = Boolean.TRUE.equals(modoEdic) && a != null;
    String error  = (String) request.getAttribute("error");
    String nombre = (String) session.getAttribute("nombreUsuario");

    String vNombres      = esEdit && a.getNombres()      != null ? a.getNombres()      : "";
    String vApellidos    = esEdit && a.getApellidos()    != null ? a.getApellidos()    : "";
    String vNacionalidad = esEdit && a.getNacionalidad() != null ? a.getNacionalidad() : "";
    String vFecha        = esEdit && a.getFechaNacimiento() != null ? a.getFechaNacimiento().toString() : "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title><%= esEdit ? "Editar" : "Nuevo" %> Autor · Biblioteca URB</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<header class="header">
    <a href="<%= request.getContextPath() %>/inicio.jsp" class="header-brand">
        <span class="header-owl">&#129417;</span>
        <div><div class="header-title">Biblioteca URB</div></div>
    </a>
    <div class="header-user">
        <span class="user-chip">&#129417; <%= nombre %></span>
        <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
    </div>
</header>

<div class="action-bar compact">
    <a href="<%= request.getContextPath() %>/autor" class="btn-back">&#8592; Volver a Autores</a>
    <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">
        <%= esEdit ? "&#9998; Editar Autor: " + a.getNombreCompleto() : "&#9997;&#65039; Registrar nuevo Autor" %>
    </h2>
</div>

<% if (error != null && !error.isEmpty()) { %>
<div class="alert alert-error" style="max-width:700px;margin:.8rem auto 0">&#9888; <%= error %></div>
<% } %>

<main class="main-container" style="max-width:700px">
    <form action="<%= request.getContextPath() %>/autor?accion=<%= esEdit ? "actualizar" : "insertar" %>"
          method="post" class="form-card needs-validation" novalidate>
        <% if (esEdit) { %><input type="hidden" name="id" value="<%= a.getIdAutor() %>"><% } %>

        <div class="form-section">&#9997;&#65039; Datos del Autor</div>

        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Nombres <span class="req">*</span></label>
                <input type="text" name="nombres" value="<%= vNombres %>" class="form-control"
                       placeholder="Nombres del autor" required maxlength="100">
            </div>
            <div class="form-group">
                <label class="form-label">Apellidos <span class="req">*</span></label>
                <input type="text" name="apellidos" value="<%= vApellidos %>" class="form-control"
                       placeholder="Apellidos del autor" required maxlength="100">
            </div>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Nacionalidad</label>
                <input type="text" name="nacionalidad" value="<%= vNacionalidad %>" class="form-control"
                       placeholder="Ej: Colombiana, Española..." maxlength="80">
            </div>
            <div class="form-group">
                <label class="form-label">Fecha de Nacimiento</label>
                <input type="date" name="fechaNacimiento" value="<%= vFecha %>" class="form-control">
            </div>
        </div>

        <div style="display:flex;gap:1rem;margin-top:1.5rem">
            <button type="submit" class="btn-primary" style="flex:1">
                &#10003; <%= esEdit ? "Guardar cambios" : "Registrar Autor" %>
            </button>
            <a href="<%= request.getContextPath() %>/autor" class="btn-secondary" style="flex:1;text-align:center;line-height:2.4">
                Cancelar
            </a>
        </div>
    </form>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function() {
        'use strict';
        document.querySelector('.needs-validation').addEventListener('submit', function(e) {
            if (!this.checkValidity()) { e.preventDefault(); e.stopPropagation(); }
            this.classList.add('was-validated');
        });
    })();
</script>
<div class="gatito-f" title="Biblicat 🐱" onclick="this.textContent=['🐱','😸','😺','🐈','😻'][Math.floor(Math.random()*5)]">🐱</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body>
</html>