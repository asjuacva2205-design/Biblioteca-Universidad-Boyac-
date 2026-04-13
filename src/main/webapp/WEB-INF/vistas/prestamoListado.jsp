<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*,java.time.*,java.time.temporal.ChronoUnit" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Prestamo> prestamos    = (List<Prestamo>)     request.getAttribute("prestamos");
    List<Prestamo> pendientes   = (List<Prestamo>)     request.getAttribute("pendientes");
    List<Notificacion> notifs   = (List<Notificacion>) request.getAttribute("notificaciones");
    String exito  = (String) request.getAttribute("exito");
    String error  = (String) request.getAttribute("error");
    String tipo   = (String) session.getAttribute("tipoUsuario");
    String nombre = (String) session.getAttribute("nombreUsuario");
    boolean esAdmin   = "ADMIN".equalsIgnoreCase(tipo);
    boolean esDocente = "DOCENTE".equalsIgnoreCase(tipo);
    if (prestamos  == null) prestamos  = new ArrayList<>();
    if (pendientes == null) pendientes = new ArrayList<>();
    if (notifs     == null) notifs     = new ArrayList<>();
    String tituloPage = esAdmin ? "Todos los Pr&eacute;stamos" : esDocente ? "Pr&eacute;stamos de Estudiantes" : "Mis Pr&eacute;stamos";
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Pr&eacute;stamos · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<style>
/* Notificaciones */
.notif-panel{max-width:1100px;margin:1rem auto;padding:0 1.5rem}
.notif-card{background:rgba(245,158,11,.1);border:1px solid rgba(245,158,11,.3);border-radius:14px;padding:1.2rem 1.5rem;margin-bottom:1rem;animation:fadeInDown .4s ease}
.notif-header{display:flex;align-items:center;gap:.6rem;margin-bottom:.8rem}
.notif-titulo{font-weight:700;color:#fcd34d;font-size:.95rem}
.notif-badge{background:rgba(245,158,11,.3);color:#fcd34d;border-radius:20px;padding:.15rem .65rem;font-size:.75rem;font-weight:700}
.notif-item{display:flex;align-items:center;justify-content:space-between;
  background:rgba(255,255,255,.04);border:1px solid rgba(255,255,255,.08);border-radius:10px;
  padding:.8rem 1rem;margin-bottom:.5rem;flex-wrap:wrap;gap:.6rem;
  transition:all .3s ease}
.notif-item:hover{background:rgba(255,255,255,.08);transform:translateX(4px)}
.notif-info{display:flex;flex-direction:column;gap:.2rem}
.notif-msg{font-size:.88rem;color:var(--texto-primary);font-weight:500}
.notif-fecha{font-size:.75rem;color:var(--texto-second)}
.notif-actions{display:flex;gap:.5rem}

/* Estado solicitud chips */
.chip-sol-pendiente{background:rgba(245,158,11,.15);color:#fcd34d;border:1px solid rgba(245,158,11,.3)}
.chip-sol-aprobado {background:rgba(52,211,153,.15);color:#6ee7b7;border:1px solid rgba(52,211,153,.3)}
.chip-sol-rechazado{background:rgba(239,68,68,.12);color:#fca5a5;border:1px solid rgba(239,68,68,.25)}

/* Tema switcher */
.tema-switcher-bar{display:flex;align-items:center;gap:.4rem;background:rgba(255,255,255,.06);
  border:1px solid rgba(167,139,250,.2);border-radius:25px;padding:.2rem}
.tema-btn-sm{background:transparent;border:none;padding:.35rem .7rem;border-radius:20px;
  font-size:.72rem;cursor:pointer;color:rgba(255,255,255,.5);transition:all .2s}
.tema-btn-sm:hover{color:rgba(255,255,255,.8)}
.tema-btn-sm.active{background:rgba(167,139,250,.3);color:#e0d7ff}

/* Dias info card */
.dias-info{display:flex;align-items:center;gap:.4rem;padding:.3rem .7rem;border-radius:8px;font-size:.75rem;font-weight:700}
.dias-ok{background:rgba(52,211,153,.12);color:#6ee7b7;border:1px solid rgba(52,211,153,.2)}
.dias-warning{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.2)}
.dias-danger{background:rgba(239,68,68,.12);color:#fca5a5;border:1px solid rgba(239,68,68,.2)}

/* Progress bar mini */
.progress-mini{width:80px;height:5px;background:rgba(255,255,255,.1);border-radius:3px;overflow:hidden}
.progress-mini-bar{height:100%;border-radius:3px}
.progress-mini-bar.ok{background:linear-gradient(90deg,#34d399,#6ee7b7)}
.progress-mini-bar.warning{background:linear-gradient(90deg,#f59e0b,#fcd34d)}
.progress-mini-bar.danger{background:linear-gradient(90deg,#ef4444,#f87171)}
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
    <a href="<%= request.getContextPath() %>/prestamo" class="nav-item active">&#128203; Pr&eacute;stamos</a>
    <% if (esAdmin) { %><a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a><% } %>
    <% if (!esDocente && !esAdmin) { %><a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a><% } %>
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

<div class="action-bar">
  <h1 class="page-title">&#128203; <%= tituloPage %>
    <span style="font-size:.85rem;background:rgba(167,139,250,.2);padding:.15rem .65rem;border-radius:20px;margin-left:.4rem"><%= prestamos.size() %></span>
  </h1>
  <div class="action-bar-right">
    <a href="<%= request.getContextPath() %>/prestamo?accion=nuevo" class="btn-primary">&#43; Solicitar pr&eacute;stamo</a>
  </div>
</div>

<% if (exito!=null) { %>
<!-- MODAL DE ÉXITO BONITO -->
<div class="success-modal-overlay" id="successModal">
  <div class="success-modal-box">
    <div class="success-icon">&#10003;</div>
    <h2 class="success-titulo">&#161;Operaci&oacute;n Exitosa!</h2>
    <p class="success-mensaje"><%= exito %></p>
    <button class="success-btn" onclick="cerrarModalExito()">Entendido</button>
  </div>
</div>
<style>
.success-modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:flex;align-items:center;justify-content:center;padding:1.5rem;animation:fadeIn .3s ease}
@keyframes fadeIn{from{opacity:0}to{opacity:1}}
@keyframes bounceIn{0%{transform:scale(.5);opacity:0}60%{transform:scale(1.08)}100%{transform:scale(1);opacity:1}}
@keyframes checkPop{0%{transform:scale(0)}50%{transform:scale(1.3)}100%{transform:scale(1)}}
.success-modal-box{background:linear-gradient(135deg,rgba(30,60,30,.98),rgba(15,40,25,.98));
  border:2px solid rgba(52,211,153,.4);border-radius:24px;max-width:400px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1);
  box-shadow:0 30px 70px rgba(0,0,0,.5),0 0 60px rgba(52,211,153,.15)}
.success-icon{width:80px;height:80px;background:linear-gradient(135deg,#34d399,#10b981);
  border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 1.2rem;
  font-size:2.5rem;color:#fff;animation:checkPop .6s ease .2s both;
  box-shadow:0 8px 30px rgba(52,211,153,.4)}
.success-titulo{font-size:1.5rem;font-weight:800;color:#6ee7b7;margin-bottom:.6rem}
.success-mensaje{color:rgba(255,255,255,.8);font-size:1rem;line-height:1.6;margin-bottom:1.5rem}
.success-btn{background:linear-gradient(135deg,#10b981,#34d399);color:#fff;border:none;
  padding:.8rem 2rem;border-radius:25px;font-size:1rem;font-weight:700;cursor:pointer;
  transition:all .3s;box-shadow:0 6px 20px rgba(52,211,153,.35)}
.success-btn:hover{transform:translateY(-3px);box-shadow:0 10px 30px rgba(52,211,153,.5)}
</style>
<script>
function cerrarModalExito(){document.getElementById('successModal').style.display='none';}
setTimeout(()=>{const m=document.getElementById('successModal');if(m)m.style.display='none';},5000);
</script>
<% } %>
<% if (error !=null) { %>
<!-- MODAL DE ERROR BONITO -->
<div class="error-modal-overlay" id="errorModal">
  <div class="error-modal-box">
    <div class="error-icon">&#9888;</div>
    <h2 class="error-titulo">&#161;Atenci&oacute;n!</h2>
    <p class="error-mensaje"><%= error %></p>
    <button class="error-btn" onclick="cerrarModalError()">Entendido</button>
  </div>
</div>
<style>
.error-modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:flex;align-items:center;justify-content:center;padding:1.5rem;animation:fadeIn .3s ease}
.error-modal-box{background:linear-gradient(135deg,rgba(60,20,30,.98),rgba(40,15,25,.98));
  border:2px solid rgba(239,68,68,.4);border-radius:24px;max-width:400px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1);
  box-shadow:0 30px 70px rgba(0,0,0,.5),0 0 60px rgba(239,68,68,.15)}
.error-icon{width:80px;height:80px;background:linear-gradient(135deg,#ef4444,#dc2626);
  border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 1.2rem;
  font-size:2.5rem;color:#fff;animation:checkPop .6s ease .2s both;
  box-shadow:0 8px 30px rgba(239,68,68,.4)}
.error-titulo{font-size:1.5rem;font-weight:800;color:#fca5a5;margin-bottom:.6rem}
.error-mensaje{color:rgba(255,255,255,.8);font-size:1rem;line-height:1.6;margin-bottom:1.5rem}
.error-btn{background:linear-gradient(135deg,#dc2626,#ef4444);color:#fff;border:none;
  padding:.8rem 2rem;border-radius:25px;font-size:1rem;font-weight:700;cursor:pointer;
  transition:all .3s;box-shadow:0 6px 20px rgba(239,68,68,.35)}
.error-btn:hover{transform:translateY(-3px);box-shadow:0 10px 30px rgba(239,68,68,.5)}
</style>
<script>
function cerrarModalError(){document.getElementById('errorModal').style.display='none';}
</script>
<% } %>

<!-- PANEL DE NOTIFICACIONES (solo admin) -->
<% if (esAdmin && !notifs.isEmpty()) { %>
<div class="notif-panel">
  <div class="notif-card">
    <div class="notif-header">
      <span style="font-size:1.3rem">&#128276;</span>
      <span class="notif-titulo">Solicitudes pendientes de aprobaci&oacute;n</span>
      <span class="notif-badge"><%= notifs.size() %> nueva<%= notifs.size()==1?"":"s" %></span>
      <a href="<%= request.getContextPath() %>/prestamo?accion=marcarLeidas" style="margin-left:auto;font-size:.75rem;color:var(--texto-second);text-decoration:none">Marcar todas como le&iacute;das</a>
    </div>
    <% for (Notificacion n : notifs) { %>
    <div class="notif-item">
      <div class="notif-info">
        <span class="notif-msg">&#128218; <%= n.getMensaje() %></span>
        <span class="notif-fecha">Libro: <strong><%= n.getTituloLibro() %></strong> &middot; <%= n.getFechaStr() %></span>
      </div>
      <div class="notif-actions">
        <a href="<%= request.getContextPath() %>/prestamo?accion=aprobar&id=<%= n.getIdPrestamo() %>&idNotif=<%= n.getIdNotificacion() %>"
           class="btn-aprobar-anim" onclick="return confirm('&#191;Aprobar este pr\u00e9stamo?')">
          <span>&#10003; Aprobar</span>
        </a>
        <a href="<%= request.getContextPath() %>/prestamo?accion=rechazar&id=<%= n.getIdPrestamo() %>&idNotif=<%= n.getIdNotificacion() %>"
           style="background:rgba(239,68,68,.15);color:#f87171;border:1px solid rgba(239,68,68,.3);
           padding:.4rem .9rem;border-radius:10px;font-size:.82rem;font-weight:700;text-decoration:none;transition:all .2s"
           onmouseover="this.style.background='#ef4444';this.style.color='#fff'"
           onmouseout="this.style.background='rgba(239,68,68,.15)';this.style.color='#f87171'"
           onclick="return confirm('&#191;Rechazar esta solicitud?')">&#10005; Rechazar</a>
      </div>
    </div>
    <% } %>
  </div>
</div>
<% } %>


<div style="max-width:1200px;margin:.5rem auto;padding:0 1.5rem;display:flex;gap:.7rem;flex-wrap:wrap">
  <input type="text" id="fPrestQ" placeholder="Buscar por libro o usuario..." oninput="filtrarPrestamos()"
    style="flex:1;min-width:200px;padding:.55rem .9rem;background:rgba(255,255,255,.05);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.86rem;outline:none;transition:all .2s ease"
    onfocus="this.style.borderColor='#a78bfa'" onblur="this.style.borderColor='rgba(167,139,250,.25)'">
  <select id="fPrestEst" onchange="filtrarPrestamos()" style="padding:.55rem 1rem;background:rgba(30,10,80,.8);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.86rem;outline:none;cursor:pointer">
    <option value="">Todos</option>
    <option value="ACTIVO">&#128228; Activos</option>
    <option value="DEVUELTO">&#10003; Devueltos</option>
    <option value="VENCIDO">&#9888; Vencidos</option>
    <option value="PENDIENTE">&#9201; Pendientes</option>
  </select>
</div>
<script>
function filtrarPrestamos(){
  const q=(document.getElementById('fPrestQ').value||'').toLowerCase();
  const est=document.getElementById('fPrestEst').value;
  document.querySelectorAll('.data-table tbody tr').forEach(row=>{
    const texto=row.innerText.toLowerCase();
    const chip=row.querySelector('.chip');
    const estado=chip?chip.textContent.trim():'';
    const ok=(!q||texto.includes(q))&&(!est||estado===est||texto.includes(est.toLowerCase()));
    row.style.display=ok?'':'none';
  });
}
</script>
<main class="table-container">
<% if (prestamos.isEmpty()) { %>
<div class="empty-state">
  <span class="empty-icon">&#128203;</span>
  <h3><%= esDocente?"No hay pr\u00e9stamos de estudiantes":"No hay pr\u00e9stamos registrados" %></h3>
  <p>Usa el bot&oacute;n para solicitar un pr&eacute;stamo.</p>
</div>
<% } else { %>
<div class="table-wrapper">
<table class="data-table">
  <thead><tr>
    <th>#</th><th>Libro</th>
    <% if (!("ESTUDIANTE".equals(tipo))) { %><th>Usuario</th><% } %>
    <th>Prestado</th><th>Vence</th><th>Tiempo</th><th>Devuelto</th>
    <th>Solicitud</th><th>Estado</th>
    <% if (esAdmin) { %><th>Acciones</th><% } %>
  </tr></thead>
  <tbody>
  <% for (Prestamo p : prestamos) {
       String clsSol = "PENDIENTE".equals(p.getEstadoSolicitud()) ? "chip-sol-pendiente" :
                       "APROBADO".equals(p.getEstadoSolicitud())  ? "chip-sol-aprobado"  : "chip-sol-rechazado";
       String clsEst = p.isVencido() ? "chip-vencido" : "DEVUELTO".equals(p.getEstado()) ? "chip-devuelto" : "chip-activo";
       String lbEst  = p.isVencido() ? "VENCIDO"      : p.getEstado();
       
       // Calcular dias
       long diasRestantes = p.getDiasRestantes();
       long diasTotales = p.getDiasTotalesPrestamo();
       long diasTranscurridos = p.getDiasTranscurridos();
       double progreso = diasTotales > 0 ? Math.min(100, (diasTranscurridos * 100.0 / diasTotales)) : 0;
       String diasClass = diasRestantes < 0 ? "dias-danger" : diasRestantes <= 2 ? "dias-warning" : "dias-ok";
       String progressClass = diasRestantes < 0 ? "danger" : diasRestantes <= 2 ? "warning" : "ok";
  %>
  <tr style="animation-delay:<%= prestamos.indexOf(p) * 0.04 %>s">
    <td class="cell-id"><%= p.getIdPrestamo() %></td>
    <td style="font-weight:600"><%= p.getTituloLibro() %></td>
    <% if (!("ESTUDIANTE".equals(tipo))) { %>
    <td><%= p.getNombreUsuario() %><br><small style="color:var(--texto-second);font-size:.75rem"><%= p.getDocumentoUsuario() %></small></td>
    <% } %>
    <td style="font-size:.82rem"><%= p.getFechaPrestamoStr() %></td>
    <td style="font-size:.82rem"><%= p.getFechaDevEsperadaStr() %></td>
    <td>
      <% if ("APROBADO".equals(p.getEstadoSolicitud()) && "ACTIVO".equals(p.getEstado())) { %>
      <div style="display:flex;flex-direction:column;gap:.3rem;align-items:center">
        <span class="dias-info <%= diasClass %>">
          <% if (diasRestantes < 0) { %>
            &#9888; <%= Math.abs(diasRestantes) %> d&iacute;as vencido
          <% } else if (diasRestantes == 0) { %>
            &#9888; Vence hoy
          <% } else { %>
            &#128197; <%= diasRestantes %> d&iacute;as restantes
          <% } %>
        </span>
        <div class="progress-mini">
          <div class="progress-mini-bar <%= progressClass %>" style="width:<%= Math.min(100, progreso) %>%"></div>
        </div>
      </div>
      <% } else if ("DEVUELTO".equals(p.getEstado())) { %>
        <span style="color:var(--texto-second);font-size:.75rem">Completado</span>
      <% } else { %>
        <span style="color:var(--texto-second);font-size:.75rem">—</span>
      <% } %>
    </td>
    <td style="font-size:.82rem"><%= p.getFechaDevRealStr() %></td>
    <td><span class="chip <%= clsSol %>"><%= p.getEstadoSolicitud() %></span></td>
    <td><span class="chip <%= clsEst %>"><%= lbEst %></span></td>
    <% if (esAdmin) { %>
    <td class="cell-acciones">
      <% if ("APROBADO".equals(p.getEstadoSolicitud()) && "ACTIVO".equals(p.getEstado())) { %>
      <a href="<%= request.getContextPath() %>/prestamo?accion=devolver&id=<%= p.getIdPrestamo() %>" class="btn-accion btn-pagar" title="Devoluci&oacute;n">&#10004;</a>
      <% } %>
      <a href="<%= request.getContextPath() %>/prestamo?accion=eliminar&id=<%= p.getIdPrestamo() %>"
         class="btn-accion btn-eliminar" onclick="return confirm('&#191;Eliminar?')">&#128465;</a>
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

// Animación suave de filas
const rows = document.querySelectorAll('.data-table tbody tr');
rows.forEach((r, i) => {
  r.style.opacity = '0';
  r.style.transform = 'translateX(-14px)';
  setTimeout(() => {
    r.style.transition = 'all .4s cubic-bezier(.34,1,.64,1)';
    r.style.opacity = '1';
    r.style.transform = 'translateX(0)';
  }, 50 + i * 60);
});
</script>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body></html>
