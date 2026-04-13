<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Multa> multas = (List<Multa>) request.getAttribute("multas");
    String exito  = (String) request.getAttribute("exito");
    String error  = (String) request.getAttribute("error");
    String tipo   = (String) session.getAttribute("tipoUsuario");
    String nombre = (String) session.getAttribute("nombreUsuario");
    boolean esAdmin = "ADMIN".equalsIgnoreCase(tipo);
    if (multas == null) multas = new ArrayList<>();

    // Calcular totales para el panel admin
    double totalPendiente = 0, totalPagada = 0;
    int cntPendiente = 0, cntPagada = 0;
    for (Multa m : multas) {
        if ("PENDIENTE".equals(m.getEstado())) { totalPendiente += m.getMonto(); cntPendiente++; }
        else { totalPagada += m.getMonto(); cntPagada++; }
    }
    
    // Tarifa actual (por defecto 500)
    Double tarifaActual = (Double) session.getAttribute("tarifaMulta");
    if (tarifaActual == null) tarifaActual = 500.0;
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Multas · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<style>
/* ── Panel resumen admin ── */
.multa-resumen{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:1rem;
  max-width:1100px;margin:1.5rem auto;padding:0 1.5rem}
.multa-stat-card{background:var(--bg-card);border:1px solid var(--border-color);border-radius:18px;
  padding:1.4rem 1.6rem;display:flex;align-items:center;gap:1rem;
  animation:fadeInUp .5s ease both;transition:all .3s}
.multa-stat-card:hover{transform:translateY(-4px);border-color:rgba(167,139,250,.4)}
.multa-stat-icon{font-size:2.4rem;flex-shrink:0;filter:drop-shadow(0 2px 10px rgba(0,0,0,.4))}
.multa-stat-val{font-size:1.5rem;font-weight:900;line-height:1}
.multa-stat-lbl{font-size:.75rem;color:var(--texto-second);margin-top:.2rem}
@keyframes fadeInUp{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:translateY(0)}}

/* ── Config panel ── */
.config-bar{max-width:1100px;margin:.5rem auto 1rem;padding:0 1.5rem}
.config-card{background:rgba(245,158,11,.08);border:1px solid rgba(245,158,11,.25);border-radius:16px;
  padding:1rem 1.5rem;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:.8rem}
.config-info{display:flex;align-items:center;gap:.7rem}
.config-texto{font-size:.88rem;color:rgba(255,255,255,.8)}
.config-monto{font-weight:800;color:#fcd34d;font-size:1.1rem}
.btn-cambiar-tarifa{background:rgba(167,139,250,.2);color:#a78bfa;border:1.5px solid rgba(167,139,250,.35);
  padding:.45rem 1rem;border-radius:10px;font-size:.82rem;font-weight:700;cursor:pointer;
  transition:all .3s;text-decoration:none;display:inline-flex;align-items:center;gap:.3rem}
.btn-cambiar-tarifa:hover{background:rgba(167,139,250,.35);transform:scale(1.03);color:#c4b5fd}
.btn-generar-auto{background:linear-gradient(135deg,#f59e0b,#d97706);color:#fff;border:none;
  padding:.55rem 1.3rem;border-radius:12px;font-size:.85rem;font-weight:700;cursor:pointer;
  transition:all .3s;box-shadow:0 4px 15px rgba(245,158,11,.3);text-decoration:none;display:inline-flex;align-items:center;gap:.4rem}
.btn-generar-auto:hover{transform:translateY(-2px);box-shadow:0 8px 25px rgba(245,158,11,.5);color:#fff}

/* ── Tema switcher ── */
.tema-switcher-bar{display:flex;align-items:center;gap:.4rem;background:rgba(255,255,255,.06);
  border:1px solid rgba(167,139,250,.2);border-radius:25px;padding:.2rem}
.tema-btn-sm{background:transparent;border:none;padding:.35rem .7rem;border-radius:20px;
  font-size:.72rem;cursor:pointer;color:rgba(255,255,255,.5);transition:all .2s}
.tema-btn-sm:hover{color:rgba(255,255,255,.8)}
.tema-btn-sm.active{background:rgba(167,139,250,.3);color:#e0d7ff}

/* ── Modales bonitos (theme del proyecto) ── */
.urb-modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:flex;align-items:center;justify-content:center;padding:1.5rem;
  animation:fadeIn .3s ease}
@keyframes fadeIn{from{opacity:0}to{opacity:1}}
@keyframes bounceIn{0%{transform:scale(.5);opacity:0}60%{transform:scale(1.08)}100%{transform:scale(1);opacity:1}}
@keyframes checkPop{0%{transform:scale(0)}50%{transform:scale(1.3)}100%{transform:scale(1)}}

.urb-modal-exito{background:linear-gradient(135deg,rgba(30,60,30,.98),rgba(15,40,25,.98));
  border:2px solid rgba(52,211,153,.4);border-radius:24px;max-width:400px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1);
  box-shadow:0 30px 70px rgba(0,0,0,.5),0 0 60px rgba(52,211,153,.15)}
.urb-modal-error{background:linear-gradient(135deg,rgba(60,20,30,.98),rgba(40,15,25,.98));
  border:2px solid rgba(239,68,68,.4);border-radius:24px;max-width:400px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1);
  box-shadow:0 30px 70px rgba(0,0,0,.5),0 0 60px rgba(239,68,68,.15)}
.urb-modal-icon{width:76px;height:76px;border-radius:50%;display:flex;align-items:center;justify-content:center;
  margin:0 auto 1.1rem;font-size:2.2rem;color:#fff;animation:checkPop .6s ease .2s both}
.urb-modal-icon.exito{background:linear-gradient(135deg,#34d399,#10b981);box-shadow:0 8px 30px rgba(52,211,153,.4)}
.urb-modal-icon.error{background:linear-gradient(135deg,#ef4444,#dc2626);box-shadow:0 8px 30px rgba(239,68,68,.4)}
.urb-modal-titulo{font-size:1.4rem;font-weight:800;margin-bottom:.5rem}
.urb-modal-titulo.exito{color:#6ee7b7}
.urb-modal-titulo.error{color:#fca5a5}
.urb-modal-msg{color:rgba(255,255,255,.8);font-size:.95rem;line-height:1.6;margin-bottom:1.5rem}
.urb-modal-btn{border:none;padding:.75rem 2rem;border-radius:25px;font-size:.95rem;font-weight:700;cursor:pointer;transition:all .3s}
.urb-modal-btn.exito{background:linear-gradient(135deg,#10b981,#34d399);color:#fff;box-shadow:0 6px 20px rgba(52,211,153,.35)}
.urb-modal-btn.exito:hover{transform:translateY(-3px);box-shadow:0 10px 30px rgba(52,211,153,.5)}
.urb-modal-btn.error{background:linear-gradient(135deg,#dc2626,#ef4444);color:#fff;box-shadow:0 6px 20px rgba(239,68,68,.35)}
.urb-modal-btn.error:hover{transform:translateY(-3px);box-shadow:0 10px 30px rgba(239,68,68,.5)}

/* ── Confirmar pago ── */
.confirm-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:none;align-items:center;justify-content:center;padding:1.5rem}
.confirm-overlay.visible{display:flex;animation:fadeIn .25s ease}
.confirm-box{background:linear-gradient(135deg,rgba(20,10,60,.98),rgba(10,5,35,.98));
  border:1px solid rgba(167,139,250,.3);border-radius:22px;max-width:380px;width:100%;padding:2.2rem;
  text-align:center;animation:bounceIn .4s cubic-bezier(.34,1.4,.64,1)}
.confirm-icon{font-size:3rem;margin-bottom:.8rem}
.confirm-titulo{font-size:1.2rem;font-weight:800;color:#e0d7ff;margin-bottom:.5rem}
.confirm-msg{color:rgba(255,255,255,.7);font-size:.9rem;margin-bottom:1.5rem;line-height:1.6}
.confirm-btns{display:flex;gap:.7rem;justify-content:center}
.confirm-si{background:linear-gradient(135deg,#34d399,#10b981);color:#fff;border:none;
  padding:.65rem 1.5rem;border-radius:20px;font-weight:700;cursor:pointer;transition:all .25s}
.confirm-si:hover{transform:scale(1.05)}
.confirm-no{background:rgba(255,255,255,.08);color:#e0d7ff;border:1px solid rgba(255,255,255,.15);
  padding:.65rem 1.5rem;border-radius:20px;font-weight:600;cursor:pointer;transition:all .25s}
.confirm-no:hover{background:rgba(255,255,255,.15)}

/* Highlight row vencida */
tr.row-vencida td{ background:rgba(239,68,68,.04) }
</style>
</head>
<body>
<!-- Estrellas de fondo -->
<div class="stars-container" id="starsContainer"></div>
<!-- Lluvia para modo claro -->
<div class="rain-container" id="rainContainer"></div>

<header class="header">
  <a href="<%= request.getContextPath() %>/dashboard" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div></div>
  </a>
  <nav class="header-nav">
    <a href="<%= request.getContextPath() %>/dashboard" class="nav-item">&#128200; Dashboard</a>
    <a href="<%= request.getContextPath() %>/libro" class="nav-item">&#128218; Libros</a>
    <a href="<%= request.getContextPath() %>/prestamo" class="nav-item">&#128203; Pr&eacute;stamos</a>
    <a href="<%= request.getContextPath() %>/multa" class="nav-item active">&#128176; Multas</a>
    <% if (esAdmin) { %><a href="<%= request.getContextPath() %>/usuario" class="nav-item">&#128101; Usuarios</a><% } %>
  </nav>
  <div class="header-user">
    <!-- Tema switcher -->
    <div class="tema-switcher-bar">
      <button class="tema-btn-sm active" onclick="setTema('oscuro')" title="Noche">&#127769;</button>
      <button class="tema-btn-sm" onclick="setTema('atardecer')" title="Atardecer">&#127773;</button>
      <button class="tema-btn-sm" onclick="setTema('amanecer')" title="Amanecer">&#127774;</button>
    </div>
    <span class="user-chip">&#129417; <%= nombre %></span>
    <span class="tipo-badge tipo-<%= tipo %>"><%= tipo %></span>
    <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-inicio-visible">&#127968; Inicio</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>

<!-- ─── PANEL RESUMEN ADMIN ─── -->
<% if (esAdmin) { %>
<div class="multa-resumen">
  <div class="multa-stat-card" style="border-color:rgba(239,68,68,.3)">
    <span class="multa-stat-icon">&#9888;&#65039;</span>
    <div>
      <div class="multa-stat-val" style="color:#f87171">$<%= String.format("%,.0f", totalPendiente) %></div>
      <div class="multa-stat-lbl"><%= cntPendiente %> multas pendientes por cobrar</div>
    </div>
  </div>
  <div class="multa-stat-card" style="border-color:rgba(52,211,153,.3)">
    <span class="multa-stat-icon">&#10003;&#65039;</span>
    <div>
      <div class="multa-stat-val" style="color:#34d399">$<%= String.format("%,.0f", totalPagada) %></div>
      <div class="multa-stat-lbl"><%= cntPagada %> multas cobradas / pagadas</div>
    </div>
  </div>
  <div class="multa-stat-card" style="border-color:rgba(245,158,11,.3)">
    <span class="multa-stat-icon">&#128176;</span>
    <div>
      <div class="multa-stat-val" style="color:#fcd34d">$<%= String.format("%,.0f", totalPendiente + totalPagada) %></div>
      <div class="multa-stat-lbl"><%= multas.size() %> multas en total</div>
    </div>
  </div>
</div>

<!-- Configuración de tarifa y botón de generación automática -->
<div class="config-bar">
  <div class="config-card">
    <div class="config-info">
      <span style="font-size:1.5rem">&#128203;</span>
      <div class="config-texto">
        Tarifa por d&iacute;a de retraso: <span class="config-monto" id="tarifaDisplay">$<%= String.format("%,.0f", tarifaActual) %></span> &nbsp;|&nbsp;
        Las multas se calculan autom&aacute;ticamente seg&uacute;n los d&iacute;as vencidos.
        <button class="btn-cambiar-tarifa" onclick="abrirModalTarifa()">&#9998; Cambiar tarifa</button>
      </div>
    </div>
    <a href="#" class="btn-generar-auto" onclick="return confirmGenAuto()">
      &#9889; Generar Multas Autom&aacute;ticas
    </a>
  </div>
</div>
<% } %>

<div class="action-bar" style="flex-direction:column;align-items:flex-start;gap:.8rem">
  <div style="display:flex;justify-content:space-between;width:100%;align-items:center;flex-wrap:wrap;gap:.5rem">
    <h1 class="page-title">&#128176; Multas
      <span style="font-size:.85rem;background:rgba(167,139,250,.2);padding:.15rem .65rem;border-radius:20px;margin-left:.4rem" id="cntMultas"><%= multas.size() %></span>
    </h1>
    <% if(esAdmin){ %>
    <a href="<%= request.getContextPath() %>/multa?accion=nuevo" class="btn-primary">&#43; Nueva Multa</a>
    <% } %>
  </div>
  <div style="display:flex;gap:.7rem;flex-wrap:wrap">
    <input type="text" id="fMultaQ" placeholder="Buscar por libro o usuario..." oninput="filtrarMultas()"
      style="padding:.55rem .9rem;background:rgba(255,255,255,.05);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.86rem;outline:none;min-width:220px;transition:all .2s"
      onfocus="this.style.borderColor='#a78bfa'" onblur="this.style.borderColor='rgba(167,139,250,.25)'">
    <select id="fMultaEst" onchange="filtrarMultas()" style="padding:.55rem 1rem;background:rgba(30,10,80,.8);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.86rem;outline:none;cursor:pointer">
      <option value="">Todos los estados</option>
      <option value="PENDIENTE">&#9888;&#65039; Pendientes</option>
      <option value="PAGADA">&#10003;&#65039; Pagadas</option>
    </select>
  </div>
</div>

<!-- ─── MODALES ─── -->
<% if (exito != null) { %>
<div class="urb-modal-overlay" id="modalExito">
  <div class="urb-modal-exito">
    <div class="urb-modal-icon exito">&#10003;</div>
    <h2 class="urb-modal-titulo exito">&#161;Listo!</h2>
    <p class="urb-modal-msg"><%= exito %></p>
    <button class="urb-modal-btn exito" onclick="document.getElementById('modalExito').remove()">Entendido</button>
  </div>
</div>
<script>setTimeout(()=>{const m=document.getElementById('modalExito');if(m)m.remove();},5000);</script>
<% } %>
<% if (error != null) { %>
<div class="urb-modal-overlay" id="modalError">
  <div class="urb-modal-error">
    <div class="urb-modal-icon error">&#9888;</div>
    <h2 class="urb-modal-titulo error">&#161;Atenci&oacute;n!</h2>
    <p class="urb-modal-msg"><%= error %></p>
    <button class="urb-modal-btn error" onclick="document.getElementById('modalError').remove()">Entendido</button>
  </div>
</div>
<% } %>

<!-- MODAL CAMBIAR TARIFA -->
<div class="tarifa-modal-overlay" id="modalTarifa">
  <div class="tarifa-modal-box">
    <div class="tarifa-modal-header">
      <div class="tarifa-modal-icon">&#128176;</div>
      <h3 class="tarifa-modal-title">Cambiar Tarifa de Multa</h3>
    </div>
    <form action="<%= request.getContextPath() %>/multa" method="post" id="formTarifa">
      <input type="hidden" name="accion" value="cambiarTarifa">
      <div class="tarifa-input-group">
        <label class="tarifa-input-label">Nuevo precio por d&iacute;a de retraso ($)</label>
        <input type="number" name="nuevaTarifa" id="nuevaTarifaInput" class="tarifa-input" 
               value="<%= tarifaActual.intValue() %>" min="100" max="50000" step="100" required>
      </div>
      <p style="font-size:.78rem;color:var(--texto-second);text-align:center;margin-bottom:1rem">
        Este valor se usar&aacute; para calcular las nuevas multas generadas autom&aacute;ticamente.
      </p>
      <div class="tarifa-modal-actions">
        <button type="submit" class="tarifa-btn-guardar">&#10003; Guardar</button>
        <button type="button" class="tarifa-btn-cancelar" onclick="cerrarModalTarifa()">Cancelar</button>
      </div>
    </form>
  </div>
</div>

<!-- Confirm pago -->
<div class="confirm-overlay" id="confirmPago">
  <div class="confirm-box">
    <div class="confirm-icon">&#128176;</div>
    <h3 class="confirm-titulo">Registrar Pago</h3>
    <p class="confirm-msg">&#191;Confirmas que esta multa ha sido pagada? Esta acci&oacute;n no se puede deshacer.</p>
    <div class="confirm-btns">
      <button class="confirm-si" id="confirmPagoSi">S&iacute;, registrar pago</button>
      <button class="confirm-no" onclick="document.getElementById('confirmPago').classList.remove('visible')">Cancelar</button>
    </div>
  </div>
</div>

<!-- Confirm generar auto -->
<div class="confirm-overlay" id="confirmGenAuto">
  <div class="confirm-box">
    <div class="confirm-icon">&#9889;</div>
    <h3 class="confirm-titulo">Generar Multas Autom&aacute;ticas</h3>
    <p class="confirm-msg">Esto ejecutar&aacute; el proceso para detectar todos los pr&eacute;stamos vencidos y generar sus multas correspondientes autom&aacute;ticamente.</p>
    <div class="confirm-btns">
      <a href="<%= request.getContextPath() %>/multa?accion=generarAuto" class="confirm-si" style="text-decoration:none">&#9889; Ejecutar</a>
      <button class="confirm-no" onclick="document.getElementById('confirmGenAuto').classList.remove('visible')">Cancelar</button>
    </div>
  </div>
</div>

<main class="table-container">
<% if (multas.isEmpty()) { %>
<div class="empty-state">
  <span class="empty-icon">&#128176;</span>
  <h3>No hay multas registradas</h3>
  <p>Las multas se generan autom&aacute;ticamente al ejecutar el proceso de verificaci&oacute;n de pr&eacute;stamos vencidos.</p>
  <% if(esAdmin){ %>
  <a href="#" class="btn-generar-auto" style="margin-top:1rem" onclick="return confirmGenAuto()">&#9889; Generar ahora</a>
  <% } %>
</div>
<% } else { %>
<div class="table-wrapper">
<table class="data-table">
  <thead><tr>
    <th>#</th><th>Pr&eacute;stamo</th><th>Libro</th><th>Usuario</th>
    <th>D&iacute;as vencido</th><th>Monto</th><th>Generada</th><th>Estado</th>
    <% if(esAdmin){ %><th>Acciones</th><% } %>
  </tr></thead>
  <tbody>
  <% for (Multa m : multas) {
      boolean pendiente = "PENDIENTE".equals(m.getEstado());
  %>
  <tr class="<%= pendiente ? "row-vencida" : "" %>" style="animation-delay:<%= multas.indexOf(m) * 0.04 %>s">
    <td class="cell-id"><%= m.getIdMulta() %></td>
    <td style="font-family:monospace;font-size:.82rem">#<%= m.getIdPrestamo() %></td>
    <td style="font-size:.85rem;max-width:160px;font-weight:600"><%= m.getTituloLibro() != null ? m.getTituloLibro() : "—" %></td>
    <td style="font-size:.85rem"><%= m.getNombreUsuario() != null ? m.getNombreUsuario() : "—" %></td>
    <td style="text-align:center">
      <% if(pendiente && m.getFechaGeneracion()!=null){ %>
      <span style="background:rgba(239,68,68,.15);color:#f87171;border:1px solid rgba(239,68,68,.3);padding:.15rem .55rem;border-radius:20px;font-size:.72rem;font-weight:700">
        &#128197; <%= java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now().minusDays((int)(m.getMonto()/500)), java.time.LocalDate.now()) %> d&iacute;as
      </span>
      <% } else { %>—<% } %>
    </td>
    <td style="font-weight:800;color:#fcd34d;font-size:1rem">$<%= String.format("%,.0f", m.getMonto()) %></td>
    <td style="font-size:.82rem"><%= m.getFechaGeneracionStr() %></td>
    <td>
      <span class="chip <%= "PAGADA".equals(m.getEstado()) ? "chip-pagada" : "chip-pendiente" %>">
        <%= "PAGADA".equals(m.getEstado()) ? "&#10003; PAGADA" : "&#9888; PENDIENTE" %>
      </span>
    </td>
    <% if(esAdmin){ %>
    <td class="cell-acciones">
      <% if (pendiente) { %>
      <button class="btn-accion btn-pagar" title="Registrar pago"
        onclick="abrirConfirmPago('<%= request.getContextPath() %>/multa?accion=pagar&id=<%= m.getIdMulta() %>')">&#128176;</button>
      <% } %>
      <a href="<%= request.getContextPath() %>/multa?accion=eliminar&id=<%= m.getIdMulta() %>"
         class="btn-accion btn-eliminar" title="Eliminar"
         onclick="return confirm('¿Eliminar esta multa?')">&#128465;</a>
    </td>
    <% } %>
  </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>
</main>

<!-- Búho mini en esquina -->
<div class="mini-buho-corner" id="miniBuho" onclick="this.textContent=['&#129417;','&#128038;','&#129445;'][Math.floor(Math.random()*3)]">&#129417;</div>
<div class="mini-buho-tooltip">BiblioB&uacute;ho te observa &#128064;</div>

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
// Generar estrellas
function generarEstrellas() {
  const container = document.getElementById('starsContainer');
  container.innerHTML = '';
  for (let i = 0; i < 100; i++) {
    const star = document.createElement('div');
    star.className = 'star-global';
    const size = Math.random() * 3 + 1;
    star.style.cssText = 'width:' + size + 'px;height:' + size + 'px;top:' + Math.random() * 100 + '%;left:' + Math.random() * 100 + '%;animation-duration:' + (2 + Math.random() * 4) + 's;animation-delay:' + Math.random() * 4 + 's';
    container.appendChild(star);
  }
}

// Generar lluvia
function generarLluvia() {
  const container = document.getElementById('rainContainer');
  container.innerHTML = '';
  for (let i = 0; i < 80; i++) {
    const drop = document.createElement('div');
    drop.className = 'raindrop';
    drop.style.cssText = 'left:' + Math.random() * 100 + '%;animation-duration:' + (0.8 + Math.random() * 0.4) + 's;animation-delay:' + Math.random() * 2 + 's';
    container.appendChild(drop);
  }
}

// Tema switcher
function setTema(tema) {
  document.body.classList.remove('modo-atardecer', 'modo-amanecer');
  document.querySelectorAll('.tema-btn-sm').forEach(b => b.classList.remove('active'));
  
  if (tema === 'atardecer') {
    document.body.classList.add('modo-atardecer');
    document.querySelectorAll('.tema-btn-sm')[1].classList.add('active');
  } else if (tema === 'amanecer') {
    document.body.classList.add('modo-amanecer');
    document.querySelectorAll('.tema-btn-sm')[2].classList.add('active');
  } else {
    document.querySelectorAll('.tema-btn-sm')[0].classList.add('active');
  }
  
  localStorage.setItem('bibliotecaTema', tema);
}

// Cargar tema guardado
document.addEventListener('DOMContentLoaded', function() {
  generarEstrellas();
  generarLluvia();
  const temaGuardado = localStorage.getItem('bibliotecaTema') || 'oscuro';
  setTema(temaGuardado);
});

function filtrarMultas(){
  const q=(document.getElementById('fMultaQ').value||'').toLowerCase();
  const est=document.getElementById('fMultaEst').value;
  let vis=0;
  document.querySelectorAll('.data-table tbody tr').forEach(row=>{
    const texto=row.innerText.toLowerCase();
    const chip=row.querySelector('.chip');
    const estado=chip?chip.textContent.replace(/[^A-Z]/g,'').trim():'';
    const ok=(!q||texto.includes(q))&&(!est||estado.includes(est));
    row.style.display=ok?'':'none';if(ok)vis++;
  });
  document.getElementById('cntMultas').textContent=vis;
}

// Modal tarifa
function abrirModalTarifa() {
  document.getElementById('modalTarifa').classList.add('visible');
}
function cerrarModalTarifa() {
  document.getElementById('modalTarifa').classList.remove('visible');
}

let _pagoUrl='';
function abrirConfirmPago(url){
  _pagoUrl=url;
  document.getElementById('confirmPago').classList.add('visible');
}
document.getElementById('confirmPagoSi').addEventListener('click',()=>{
  if(_pagoUrl) window.location.href=_pagoUrl;
});
function confirmGenAuto(){
  document.getElementById('confirmGenAuto').classList.add('visible');
  return false;
}

// Animación filas entrada
const rows=document.querySelectorAll('.data-table tbody tr');
rows.forEach((r,i)=>{
  r.style.opacity='0';
  r.style.transform='translateX(-16px)';
  setTimeout(()=>{
    r.style.transition='all .4s cubic-bezier(.34,1,.64,1)';
    r.style.opacity='1';
    r.style.transform='translateX(0)';
  },60+i*60);
});
</script>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body></html>
