<%@ page import="co.biblioteca.uniboyaca.model.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    Usuario u        = (Usuario) request.getAttribute("usuario");
    Boolean modoEdic = (Boolean) request.getAttribute("modoEdicion");
    String  nombre   = (String)  session.getAttribute("nombreUsuario");
    boolean esEdit   = Boolean.TRUE.equals(modoEdic) && u != null;

    String vDoc   = esEdit && u.getDocumento()   != null ? u.getDocumento()   : "";
    String vNom   = esEdit && u.getNombres()      != null ? u.getNombres()     : "";
    String vApe   = esEdit && u.getApellidos()    != null ? u.getApellidos()   : "";
    String vEmail = esEdit && u.getEmail()        != null ? u.getEmail()       : "";
    String vTel   = esEdit && u.getTelefono()     != null ? u.getTelefono()    : "";
    String vTipo  = esEdit && u.getTipoUsuario()  != null ? u.getTipoUsuario() : "";
    String vEst   = esEdit && u.getEstado()       != null ? u.getEstado()      : "ACTIVO";
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title><%= esEdit?"Editar":"Nuevo" %> Usuario · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<header class="header">
  <a href="<%= request.getContextPath() %>/dashboard" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div></div>
  </a>
  <div class="header-user">
    <span class="user-chip">&#129417; <%= nombre %></span>
    <a href="<%= request.getContextPath() %>/logout" <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>
<div class="action-bar compact">
  <a href="<%= request.getContextPath() %>/usuario" class="btn-back">&#8592; Volver a usuarios</a>
  <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">
    <%= esEdit ? "&#9998; Editar: " + u.getNombreCompleto() : "&#128101; Registrar nuevo usuario" %>
  </h2>
</div>

<main class="main-container">
<form action="<%= request.getContextPath() %>/usuario?accion=<%= esEdit?"actualizar":"insertar" %>"
      method="post" class="form-card needs-validation" novalidate>
  <% if (esEdit) { %><input type="hidden" name="id" value="<%= u.getIdUsuario() %>"><% } %>

  <div class="form-section">&#128100; Datos personales</div>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">Documento <span class="req">*</span></label>
      <input type="text" name="documento" value="<%= vDoc %>"
             class="form-control" placeholder="N&uacute;mero de documento" required
             <%= esEdit ? "readonly style='background:rgba(255,255,255,.03);cursor:not-allowed'" : "" %>>
    </div>
    <div class="form-group">
      <label class="form-label">Tel&eacute;fono</label>
      <input type="text" name="telefono" value="<%= vTel %>" class="form-control" placeholder="3001234567" maxlength="20">
    </div>
  </div>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">Nombres <span class="req">*</span></label>
      <input type="text" name="nombres" value="<%= vNom %>" class="form-control" placeholder="Nombres" required maxlength="100">
    </div>
    <div class="form-group">
      <label class="form-label">Apellidos <span class="req">*</span></label>
      <input type="text" name="apellidos" value="<%= vApe %>" class="form-control" placeholder="Apellidos" required maxlength="100">
    </div>
  </div>
  <div class="form-row-1" style="margin-bottom:1rem">
    <div class="form-group">
      <label class="form-label">Email</label>
      <input type="email" name="email" value="<%= vEmail %>" class="form-control" placeholder="correo@uniboyaca.edu.co" maxlength="150">
    </div>
  </div>

  <div class="form-section">&#127919; Rol y estado</div>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">Tipo de usuario <span class="req">*</span></label>
      <select name="tipoUsuario" class="form-control" required>
        <option value="">-- Seleccionar --</option>
        <option value="ESTUDIANTE" <%= "ESTUDIANTE".equals(vTipo)?"selected":"" %>>ESTUDIANTE</option>
        <option value="DOCENTE"    <%= "DOCENTE".equals(vTipo)?"selected":"" %>>DOCENTE</option>
        <option value="ADMIN"      <%= "ADMIN".equals(vTipo)?"selected":"" %>>ADMIN</option>
      </select>
    </div>
    <div class="form-group">
      <label class="form-label">Estado</label>
      <select name="estado" class="form-control">
        <option value="ACTIVO"   <%= "ACTIVO".equals(vEst)?"selected":"" %>>ACTIVO</option>
        <option value="INACTIVO" <%= "INACTIVO".equals(vEst)?"selected":"" %>>INACTIVO</option>
      </select>
    </div>
  </div>
  <% if (!esEdit) { %>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">Contrase&ntilde;a inicial</label>
      <input type="text" name="password" class="form-control" placeholder="biblo123 (por defecto)" maxlength="100">
    </div>
    <div class="form-group"></div>
  </div>
  <% } %>

  <div class="form-actions">
    <a href="<%= request.getContextPath() %>/usuario" class="btn-secondary">&#10005; Cancelar</a>
    <button type="submit" class="btn-primary"><%= esEdit?"&#128190; Guardar cambios":"&#10003; Registrar usuario" %></button>
  </div>
</form>
</main>

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>document.querySelectorAll('.needs-validation').forEach(f=>f.addEventListener('submit',e=>{if(!f.checkValidity()){e.preventDefault();e.stopPropagation();}f.classList.add('was-validated');}));</script>
<script type="text/javascript">var Tawk_API=Tawk_API||{},Tawk_LoadStart=new Date();(function(){var s1=document.createElement("script"),s0=document.getElementsByTagName("script")[0];s1.async=true;s1.src='https://embed.tawk.to/YOUR_TAWK_PROPERTY_ID/YOUR_WIDGET_ID';s1.charset='UTF-8';s1.setAttribute('crossorigin','*');s0.parentNode.insertBefore(s1,s0);})();</script>


<style>
.gatito-f{position:fixed;bottom:90px;left:12px;z-index:50;font-size:2.2rem;cursor:pointer;
  animation:gf 3s ease-in-out infinite;filter:drop-shadow(0 2px 8px rgba(167,139,250,.4))}
@keyframes gf{0%,100%{transform:translateY(0) rotate(-5deg)}50%{transform:translateY(-8px) rotate(5deg)}}
.gatito-f:hover{transform:scale(1.3)}
</style>
<div class="gatito-f" title="Biblicat 🐱" onclick="this.textContent=['🐱','😸','😺','🐈','😻'][Math.floor(Math.random()*5)]">🐱</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body></html>
