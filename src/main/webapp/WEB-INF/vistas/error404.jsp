<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>404 · Biblioteca URB</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<div style="min-height:100vh;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:2rem">
  <div style="font-size:6rem;font-weight:900;color:rgba(167,139,250,.3);line-height:1">404</div>
  <div style="font-size:3rem;margin:.5rem 0">&#129417;</div>
  <div style="font-size:1.4rem;font-weight:700;color:var(--lila-palido);margin-bottom:.5rem">P&aacute;gina no encontrada</div>
  <div style="color:var(--texto-second);margin-bottom:2rem">El b&uacute;ho no encontr&oacute; lo que buscas.</div>
  <a href="<%= request.getContextPath() %>/dashboard" style="background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.7rem 1.8rem;border-radius:20px;text-decoration:none;font-weight:700">&#8592; Volver al inicio</a>
</div>

<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>

</body></html>
