<%@ page import="co.biblioteca.uniboyaca.model.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    Prestamo p   = (Prestamo) request.getAttribute("prestamo");
    String nombre = (String) session.getAttribute("nombreUsuario");
    if (p == null) { response.sendRedirect(request.getContextPath()+"/prestamo"); return; }
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Registrar Devoluci&oacute;n · Biblioteca URB</title>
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
  <a href="<%= request.getContextPath() %>/prestamo" class="btn-back">&#8592; Volver a pr&eacute;stamos</a>
  <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">&#10004; Registrar devoluci&oacute;n</h2>
</div>

<main class="main-container">
<form action="<%= request.getContextPath() %>/prestamo?accion=registrarDevolucion" method="post" class="form-card">
  <input type="hidden" name="idPrestamo" value="<%= p.getIdPrestamo() %>">
  <input type="hidden" name="idLibro"    value="<%= p.getIdLibro() %>">

  <div class="form-section">&#128203; Informaci&oacute;n del pr&eacute;stamo</div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:1rem;margin-bottom:1.2rem">
    <div style="background:rgba(255,255,255,.04);border:1px solid var(--border-color);border-radius:10px;padding:1rem">
      <div style="font-size:.72rem;color:var(--morado-lila);font-weight:700;margin-bottom:.3rem">LIBRO</div>
      <div style="font-weight:700"><%= p.getTituloLibro() %></div>
      <div style="font-size:.8rem;color:var(--texto-second)">ISBN: <%= p.getIsbnLibro() != null ? p.getIsbnLibro() : "—" %></div>
    </div>
    <div style="background:rgba(255,255,255,.04);border:1px solid var(--border-color);border-radius:10px;padding:1rem">
      <div style="font-size:.72rem;color:var(--morado-lila);font-weight:700;margin-bottom:.3rem">USUARIO</div>
      <div style="font-weight:700"><%= p.getNombreUsuario() %></div>
      <div style="font-size:.8rem;color:var(--texto-second)">Doc: <%= p.getDocumentoUsuario() %></div>
    </div>
    <div style="background:rgba(255,255,255,.04);border:1px solid var(--border-color);border-radius:10px;padding:1rem">
      <div style="font-size:.72rem;color:var(--morado-lila);font-weight:700;margin-bottom:.3rem">PRESTADO EL</div>
      <div style="font-weight:600"><%= p.getFechaPrestamoStr() %></div>
    </div>
    <div style="background:<%= p.isVencido() ? "rgba(239,68,68,.1)" : "rgba(52,211,153,.08)" %>;border:1px solid <%= p.isVencido() ? "rgba(239,68,68,.3)" : "rgba(52,211,153,.25)" %>;border-radius:10px;padding:1rem">
      <div style="font-size:.72rem;color:var(--morado-lila);font-weight:700;margin-bottom:.3rem">VENC&Iacute;A EL</div>
      <div style="font-weight:600;color:<%= p.isVencido() ? "#fca5a5" : "#6ee7b7" %>"><%= p.getFechaDevEsperadaStr() %>
        <%= p.isVencido() ? " &#128680; VENCIDO" : "" %>
      </div>
    </div>
  </div>

  <div class="form-section">&#128197; Fecha de devoluci&oacute;n real</div>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">Fecha <span class="req">*</span></label>
      <input type="date" name="fechaDevolucion" class="form-control"
             value="<%= java.time.LocalDate.now() %>" required>
    </div>
    <div class="form-group"></div>
  </div>

  <div class="form-actions">
    <a href="<%= request.getContextPath() %>/prestamo" class="btn-secondary">&#10005; Cancelar</a>
    <button type="submit" class="btn-primary">&#10004; Confirmar devoluci&oacute;n</button>
  </div>
</form>
</main>

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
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
