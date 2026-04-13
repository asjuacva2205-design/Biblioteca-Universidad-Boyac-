<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Libro>   libros   = (List<Libro>)   request.getAttribute("librosDisponibles");
    List<Usuario> usuarios = (List<Usuario>) request.getAttribute("usuarios");
    String nombre     = (String) session.getAttribute("nombreUsuario");
    String tipo       = (String) session.getAttribute("tipoUsuario");
    String usuNombre  = (String) request.getAttribute("usuarioNombre");
    Integer usuId     = (Integer) request.getAttribute("usuarioId");
    boolean esAdmin   = "ADMIN".equalsIgnoreCase(tipo);
    
    // Bloqueos
    String bloqueo = (String) request.getAttribute("bloqueo");
    String mensajeBloqueo = (String) request.getAttribute("mensajeBloqueo");
    boolean bloqueado = (bloqueo != null && !bloqueo.isEmpty());
    
    if (libros   == null) libros   = new ArrayList<>();
    if (usuarios == null) usuarios = new ArrayList<>();
    if (usuNombre == null) usuNombre = nombre;
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Nuevo Pr&eacute;stamo · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<style>
/* Modal de bloqueo bonito */
.modal-bloqueo-overlay {
  position: fixed;
  inset: 0;
  background: rgba(5, 2, 20, 0.92);
  backdrop-filter: blur(12px);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1.5rem;
  animation: fadeIn 0.4s ease;
}
@keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
@keyframes bounceIn { 
  0% { transform: scale(0.5); opacity: 0; } 
  60% { transform: scale(1.05); } 
  100% { transform: scale(1); opacity: 1; } 
}
@keyframes shake {
  0%, 100% { transform: translateX(0); }
  10%, 30%, 50%, 70%, 90% { transform: translateX(-8px); }
  20%, 40%, 60%, 80% { transform: translateX(8px); }
}
@keyframes pulse-icon {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.15); }
}

.modal-bloqueo-box {
  background: linear-gradient(135deg, rgba(40, 15, 90, 0.98), rgba(20, 8, 50, 0.98));
  border: 2px solid rgba(239, 68, 68, 0.4);
  border-radius: 28px;
  max-width: 480px;
  width: 100%;
  padding: 2.5rem;
  text-align: center;
  position: relative;
  box-shadow: 0 30px 80px rgba(0,0,0,0.6), 0 0 60px rgba(239, 68, 68, 0.2);
  animation: bounceIn 0.5s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.bloqueo-icon {
  font-size: 5rem;
  display: block;
  margin-bottom: 1.2rem;
  animation: pulse-icon 2s ease-in-out infinite;
}
.bloqueo-icon.multa { filter: drop-shadow(0 0 20px rgba(245, 158, 11, 0.6)); }
.bloqueo-icon.prestamo { filter: drop-shadow(0 0 20px rgba(96, 165, 250, 0.6)); }

.bloqueo-titulo {
  font-size: 1.6rem;
  font-weight: 800;
  color: #fca5a5;
  margin-bottom: 0.8rem;
  text-shadow: 0 2px 10px rgba(239, 68, 68, 0.3);
}

.bloqueo-mensaje {
  color: rgba(255, 255, 255, 0.85);
  font-size: 1rem;
  line-height: 1.7;
  margin-bottom: 1.8rem;
  padding: 0 0.5rem;
}

.bloqueo-monto {
  background: linear-gradient(135deg, rgba(245, 158, 11, 0.2), rgba(239, 68, 68, 0.15));
  border: 1px solid rgba(245, 158, 11, 0.4);
  border-radius: 16px;
  padding: 1rem 1.5rem;
  margin-bottom: 1.5rem;
  display: inline-block;
}
.bloqueo-monto-label {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.5);
  text-transform: uppercase;
  letter-spacing: 1px;
  display: block;
  margin-bottom: 0.3rem;
}
.bloqueo-monto-valor {
  font-size: 2rem;
  font-weight: 900;
  color: #fcd34d;
  text-shadow: 0 2px 15px rgba(245, 158, 11, 0.4);
}

.bloqueo-btns {
  display: flex;
  gap: 0.8rem;
  justify-content: center;
  flex-wrap: wrap;
}
.btn-bloqueo {
  padding: 0.75rem 1.8rem;
  border-radius: 25px;
  font-size: 0.95rem;
  font-weight: 700;
  text-decoration: none;
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  transition: all 0.3s ease;
  border: none;
  cursor: pointer;
}
.btn-bloqueo-primary {
  background: linear-gradient(135deg, #7c3aed, #a855f7);
  color: #fff;
  box-shadow: 0 6px 20px rgba(124, 58, 237, 0.4);
}
.btn-bloqueo-primary:hover {
  transform: translateY(-3px);
  box-shadow: 0 10px 30px rgba(124, 58, 237, 0.6);
  color: #fff;
}
.btn-bloqueo-secondary {
  background: rgba(255, 255, 255, 0.08);
  color: rgba(255, 255, 255, 0.8);
  border: 1.5px solid rgba(255, 255, 255, 0.2);
}
.btn-bloqueo-secondary:hover {
  background: rgba(255, 255, 255, 0.15);
  color: #fff;
}

/* Modal de confirmación */
.modal-confirm-overlay {
  position: fixed;
  inset: 0;
  background: rgba(5, 2, 20, 0.88);
  backdrop-filter: blur(10px);
  z-index: 1000;
  display: none;
  align-items: center;
  justify-content: center;
  padding: 1.5rem;
}
.modal-confirm-overlay.active {
  display: flex;
  animation: fadeIn 0.3s ease;
}

.modal-confirm-box {
  background: linear-gradient(135deg, rgba(30, 15, 80, 0.98), rgba(15, 8, 45, 0.98));
  border: 2px solid rgba(167, 139, 250, 0.35);
  border-radius: 24px;
  max-width: 420px;
  width: 100%;
  padding: 2rem;
  text-align: center;
  animation: bounceIn 0.4s cubic-bezier(0.34, 1.4, 0.64, 1);
  box-shadow: 0 30px 70px rgba(0, 0, 0, 0.5);
}

.confirm-icon {
  font-size: 4rem;
  display: block;
  margin-bottom: 1rem;
  animation: pulse-icon 2s ease-in-out infinite;
}

.confirm-titulo {
  font-size: 1.4rem;
  font-weight: 800;
  color: #e0d7ff;
  margin-bottom: 0.5rem;
}

.confirm-mensaje {
  color: rgba(255, 255, 255, 0.7);
  font-size: 0.95rem;
  line-height: 1.6;
  margin-bottom: 1.5rem;
}

.confirm-detalle {
  background: rgba(124, 58, 237, 0.12);
  border: 1px solid rgba(167, 139, 250, 0.25);
  border-radius: 14px;
  padding: 1rem;
  margin-bottom: 1.5rem;
  text-align: left;
}
.confirm-detalle-item {
  display: flex;
  justify-content: space-between;
  padding: 0.4rem 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
}
.confirm-detalle-item:last-child { border-bottom: none; }
.confirm-detalle-label {
  color: rgba(255, 255, 255, 0.5);
  font-size: 0.82rem;
}
.confirm-detalle-valor {
  color: #c4b5fd;
  font-size: 0.88rem;
  font-weight: 600;
}

.confirm-btns {
  display: flex;
  gap: 0.7rem;
  justify-content: center;
}
</style>
</head>
<body>
<header class="header">
  <a href="<%= request.getContextPath() %>/dashboard" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div></div>
  </a>
  <div class="header-user">
    <span class="user-chip">&#129417; <%= nombre %></span>
    <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>
<div class="action-bar compact">
  <a href="<%= request.getContextPath() %>/prestamo" class="btn-back">&#8592; Volver a pr&eacute;stamos</a>
  <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">&#128203; Registrar nuevo pr&eacute;stamo</h2>
</div>

<% if (bloqueado) { %>
<!-- MODAL DE BLOQUEO -->
<div class="modal-bloqueo-overlay">
  <div class="modal-bloqueo-box">
    <% if ("MULTA".equals(bloqueo)) { %>
    <span class="bloqueo-icon multa">&#128176;</span>
    <h2 class="bloqueo-titulo">&#9888;&#65039; Tienes una multa pendiente</h2>
    <p class="bloqueo-mensaje">
      No puedes solicitar nuevos pr&eacute;stamos hasta que pagues tu multa. 
      Por favor, ac&eacute;rcate a la biblioteca o paga en l&iacute;nea.
    </p>
    <div class="bloqueo-monto">
      <span class="bloqueo-monto-label">Monto a pagar</span>
      <span class="bloqueo-monto-valor"><%= mensajeBloqueo != null && mensajeBloqueo.contains("$") ? mensajeBloqueo.substring(mensajeBloqueo.indexOf("$"), mensajeBloqueo.indexOf("$") + mensajeBloqueo.substring(mensajeBloqueo.indexOf("$")).indexOf(".") > 0 ? mensajeBloqueo.indexOf(".") + 4 : mensajeBloqueo.length()) : "$0" %></span>
    </div>
    <div class="bloqueo-btns">
      <a href="<%= request.getContextPath() %>/multa" class="btn-bloqueo btn-bloqueo-primary">
        &#128179; Ver mis multas
      </a>
      <a href="<%= request.getContextPath() %>/prestamo" class="btn-bloqueo btn-bloqueo-secondary">
        &#8592; Volver
      </a>
    </div>
    <% } else if ("PRESTAMO".equals(bloqueo)) { %>
    <span class="bloqueo-icon prestamo">&#128218;</span>
    <h2 class="bloqueo-titulo">&#128214; Ya tienes un libro</h2>
    <p class="bloqueo-mensaje">
      Actualmente tienes un libro en pr&eacute;stamo o una solicitud pendiente de aprobaci&oacute;n. 
      Debes devolverlo antes de poder solicitar otro.
    </p>
    <div class="bloqueo-btns">
      <a href="<%= request.getContextPath() %>/prestamo" class="btn-bloqueo btn-bloqueo-primary">
        &#128203; Ver mis pr&eacute;stamos
      </a>
      <a href="<%= request.getContextPath() %>/dashboard" class="btn-bloqueo btn-bloqueo-secondary">
        &#127968; Ir al panel
      </a>
    </div>
    <% } %>
  </div>
</div>
<% } %>

<main class="main-container">
<form id="formPrestamo" action="<%= request.getContextPath() %>/prestamo?accion=insertar" method="post" class="form-card needs-validation" novalidate <%= bloqueado ? "style='opacity:0.3;pointer-events:none'" : "" %>>
  <div class="form-section">&#128218; Seleccionar libro disponible</div>
  <div class="form-row-1" style="margin-bottom:1rem">
    <div class="form-group">
      <label class="form-label">Libro <span class="req">*</span></label>
      <select name="idLibro" id="selectLibro" class="form-control" required>
        <option value="">-- Seleccionar libro --</option>
        <% for (Libro l : libros) { %>
        <option value="<%= l.getIdLibro() %>" data-titulo="<%= l.getTitulo() %>"><%= l.getTitulo() %> (<%= l.getIsbn() != null ? l.getIsbn() : "sin ISBN" %>)</option>
        <% } %>
      </select>
    </div>
  </div>

  <div class="form-section">&#128100; Usuario</div>
  <div class="form-row-1" style="margin-bottom:1rem">
    <div class="form-group">
      <label class="form-label">Usuario <span class="req">*</span></label>
      <% if (esAdmin) { %>
      <select name="idUsuario" id="selectUsuario" class="form-control" required>
        <option value="">-- Seleccionar usuario --</option>
        <% for (Usuario u : usuarios) { %>
        <option value="<%= u.getIdUsuario() %>" data-nombre="<%= u.getNombreCompleto() %>"><%= u.getNombreCompleto() %> — Doc: <%= u.getDocumento() %> (<%= u.getTipoUsuario() %>)</option>
        <% } %>
      </select>
      <% } else { %>
      <input type="hidden" name="idUsuario" value="<%= usuId %>">
      <input type="text" id="nombreUsuarioInput" class="form-control" value="<%= usuNombre %>" readonly
             style="background:rgba(167,139,250,.08);color:var(--lila-palido);cursor:default;border-color:rgba(167,139,250,.2)">
      <% } %>
    </div>
  </div>

  <div class="form-section">&#9201; Duraci&oacute;n</div>
  <div class="form-row">
    <div class="form-group">
      <label class="form-label">D&iacute;as de pr&eacute;stamo</label>
      <input type="number" name="diasPrestamo" id="diasPrestamo" value="7" class="form-control" min="1" max="30">
    </div>
    <div class="form-group"></div>
  </div>

  <div class="form-actions">
    <a href="<%= request.getContextPath() %>/prestamo" class="btn-secondary">&#10005; Cancelar</a>
    <button type="button" onclick="mostrarConfirmacion()" class="btn-primary">&#10003; Solicitar pr&eacute;stamo</button>
  </div>
</form>
</main>

<!-- MODAL DE CONFIRMACIÓN -->
<div class="modal-confirm-overlay" id="modalConfirm">
  <div class="modal-confirm-box">
    <span class="confirm-icon">&#128203;</span>
    <h2 class="confirm-titulo">Confirmar solicitud</h2>
    <p class="confirm-mensaje">¿Est&aacute;s seguro de que deseas solicitar este pr&eacute;stamo?</p>
    <div class="confirm-detalle">
      <div class="confirm-detalle-item">
        <span class="confirm-detalle-label">Libro</span>
        <span class="confirm-detalle-valor" id="confirmLibro">-</span>
      </div>
      <div class="confirm-detalle-item">
        <span class="confirm-detalle-label">Usuario</span>
        <span class="confirm-detalle-valor" id="confirmUsuario">-</span>
      </div>
      <div class="confirm-detalle-item">
        <span class="confirm-detalle-label">D&iacute;as</span>
        <span class="confirm-detalle-valor" id="confirmDias">7</span>
      </div>
    </div>
    <div class="confirm-btns">
      <button type="button" onclick="cerrarConfirmacion()" class="btn-bloqueo btn-bloqueo-secondary">
        &#10005; Cancelar
      </button>
      <button type="button" onclick="enviarFormulario()" class="btn-bloqueo btn-bloqueo-primary">
        &#10003; S&iacute;, confirmar
      </button>
    </div>
  </div>
</div>

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
// Validación Bootstrap
document.querySelectorAll('.needs-validation').forEach(f=>f.addEventListener('submit',e=>{
  if(!f.checkValidity()){e.preventDefault();e.stopPropagation();}
  f.classList.add('was-validated');
}));

// Mostrar confirmación
function mostrarConfirmacion() {
  const form = document.getElementById('formPrestamo');
  if (!form.checkValidity()) {
    form.classList.add('was-validated');
    return;
  }
  
  // Obtener valores
  const selectLibro = document.getElementById('selectLibro');
  const libroText = selectLibro.options[selectLibro.selectedIndex].dataset.titulo || selectLibro.options[selectLibro.selectedIndex].text;
  
  <% if (esAdmin) { %>
  const selectUsuario = document.getElementById('selectUsuario');
  const usuarioText = selectUsuario.options[selectUsuario.selectedIndex].dataset.nombre || 'Usuario';
  <% } else { %>
  const usuarioText = '<%= usuNombre %>';
  <% } %>
  
  const dias = document.getElementById('diasPrestamo').value;
  
  document.getElementById('confirmLibro').textContent = libroText.substring(0, 40) + (libroText.length > 40 ? '...' : '');
  document.getElementById('confirmUsuario').textContent = usuarioText;
  document.getElementById('confirmDias').textContent = dias + ' días';
  
  document.getElementById('modalConfirm').classList.add('active');
}

function cerrarConfirmacion() {
  document.getElementById('modalConfirm').classList.remove('active');
}

function enviarFormulario() {
  document.getElementById('formPrestamo').submit();
}

// Cerrar con Escape
document.addEventListener('keydown', e => {
  if (e.key === 'Escape') cerrarConfirmacion();
});
</script>

<style>
.gatito-f{position:fixed;bottom:90px;left:12px;z-index:50;font-size:2.2rem;cursor:pointer;
  animation:gf 3s ease-in-out infinite;filter:drop-shadow(0 2px 8px rgba(167,139,250,.4))}
@keyframes gf{0%,100%{transform:translateY(0) rotate(-5deg)}50%{transform:translateY(-8px) rotate(5deg)}}
.gatito-f:hover{transform:scale(1.3)}
</style>
<div class="gatito-f" title="Biblicat" onclick="this.textContent=['🐱','😸','😺','🐈','😻'][Math.floor(Math.random()*5)]">🐱</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body></html>
