<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%
    String msg = (String) request.getAttribute("mensajeError");
    if (msg == null) msg = "Error interno del servidor.";
    // Evitar que se cachee esta página de error
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Error · Biblioteca URB</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<div style="min-height:100vh;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:2rem">
  <div style="font-size:6rem;font-weight:900;color:rgba(239,68,68,.3);line-height:1">500</div>
  <div style="font-size:3rem;margin:.5rem 0">&#129417;</div>
  <div style="font-size:1.4rem;font-weight:700;color:#fca5a5;margin-bottom:.5rem">Error del servidor</div>
  <div style="background:rgba(239,68,68,.1);border:1px solid rgba(239,68,68,.3);border-radius:10px;padding:1rem 1.5rem;max-width:500px;margin:.8rem auto 2rem;font-family:monospace;font-size:.82rem;color:#fca5a5;text-align:left"><%= msg %></div>
  <p style="color:var(--texto-second);margin-bottom:1.5rem;font-size:.9rem">Verifica que MySQL est&eacute; corriendo y la BD fue creada con el script SQL.</p>
  <div style="display:flex;gap:1rem;flex-wrap:wrap;justify-content:center">
    <a href="<%= request.getContextPath() %>/login" style="background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.7rem 1.8rem;border-radius:20px;text-decoration:none;font-weight:700">&#128274; Ingresar</a>
    <a href="<%= request.getContextPath() %>/inicio.jsp" style="background:rgba(255,255,255,.08);color:#c4b5fd;padding:.7rem 1.8rem;border-radius:20px;text-decoration:none;font-weight:700;border:1px solid rgba(167,139,250,.3)">&#127968; Inicio</a>
  </div>
</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>

</body></html>
