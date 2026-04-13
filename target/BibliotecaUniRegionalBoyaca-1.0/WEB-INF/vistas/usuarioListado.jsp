<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Usuario> usuarios = (List<Usuario>) request.getAttribute("usuarios");
    String exito  = (String) request.getAttribute("exito");
    String error  = (String) request.getAttribute("error");
    String nombre = (String) session.getAttribute("nombreUsuario");
    if (usuarios == null) usuarios = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Usuarios · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<header class="header">
  <a href="<%= request.getContextPath() %>/dashboard" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div></div>
  </a>
  <nav class="header-nav">
    <a href="<%= request.getContextPath() %>/dashboard" class="nav-item">&#128200; Dashboard</a>
    <a href="<%= request.getContextPath() %>/libro" class="nav-item">&#128218; Libros</a>
    <a href="<%= request.getContextPath() %>/prestamo" class="nav-item">&#128203; Pr&eacute;stamos</a>
    <a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a>
    <a href="<%= request.getContextPath() %>/usuario" class="nav-item active">&#128101; Usuarios</a>
  </nav>
  <div class="header-user">
    <span class="user-chip">&#129417; <%= nombre %></span>
    <a href="<%= request.getContextPath() %>/logout" <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>

<div class="action-bar">
  <h1 class="page-title">&#128101; Usuarios <span style="font-size:.85rem;background:rgba(167,139,250,.2);padding:.15rem .65rem;border-radius:20px;margin-left:.4rem"><%= usuarios.size() %></span></h1>
  <div class="action-bar-right">
    <a href="<%= request.getContextPath() %>/usuario?accion=nuevo" class="btn-primary">&#43; Nuevo Usuario</a>
  </div>
</div>

<% if (exito != null) { %><div class="alert alert-exito">&#10003; <%= exito %></div><% } %>
<% if (error  != null) { %><div class="alert alert-error">&#9888; <%= error %></div><% } %>

<main class="table-container">
<% if (usuarios.isEmpty()) { %>
<div class="empty-state">
  <span class="empty-icon">&#128101;</span>
  <h3>No hay usuarios registrados</h3>
</div>
<% } else { %>
<div class="table-wrapper">
<table class="data-table">
  <thead><tr><th>#</th><th>Documento</th><th>Nombre</th><th>Email</th><th>Tel&eacute;fono</th><th>Tipo</th><th>Estado</th><th>Acciones</th></tr></thead>
  <tbody>
  <% for (Usuario u : usuarios) { String tipoCls = u.getTipoUsuario() != null ? u.getTipoUsuario().toLowerCase() : ""; %>
  <tr>
    <td class="cell-id"><%= u.getIdUsuario() %></td>
    <td style="font-family:monospace;font-size:.88rem"><%= u.getDocumento() %></td>
    <td style="font-weight:600"><%= u.getNombreCompleto() %></td>
    <td style="font-size:.82rem"><%= u.getEmail() != null ? u.getEmail() : "—" %></td>
    <td style="font-size:.82rem"><%= u.getTelefono() != null ? u.getTelefono() : "—" %></td>
    <td><span class="chip chip-<%= tipoCls %>"><%= u.getTipoUsuario() %></span></td>
    <td><span class="chip <%= "ACTIVO".equals(u.getEstado()) ? "chip-disponible" : "chip-vencido" %>"><%= u.getEstado() %></span></td>
    <td class="cell-acciones">
      <a href="<%= request.getContextPath() %>/usuario?accion=editar&id=<%= u.getIdUsuario() %>" class="btn-accion btn-editar" title="Editar">&#9998;</a>
      <a href="<%= request.getContextPath() %>/usuario?accion=eliminar&id=<%= u.getIdUsuario() %>"
         class="btn-accion btn-eliminar" title="Desactivar"
         onclick="return confirm('&#191;Desactivar a <%= u.getNombreCompleto().replace("'","\\'") %>?')">&#128465;</a>
    </td>
  </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>
</main>



<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script type="text/javascript">var Tawk_API=Tawk_API||{},Tawk_LoadStart=new Date();(function(){var s1=document.createElement("script"),s0=document.getElementsByTagName("script")[0];s1.async=true;s1.src='https://embed.tawk.to/YOUR_TAWK_PROPERTY_ID/YOUR_WIDGET_ID';s1.charset='UTF-8';s1.setAttribute('crossorigin','*');s0.parentNode.insertBefore(s1,s0);})();</script>
<script>const rows=document.querySelectorAll('.data-table tbody tr');rows.forEach((r,i)=>{r.style.opacity='0';r.style.transform='translateX(-14px)';setTimeout(()=>{r.style.transition='all .35s ease';r.style.opacity='1';r.style.transform='translateX(0)';},50+i*55);});</script>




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
