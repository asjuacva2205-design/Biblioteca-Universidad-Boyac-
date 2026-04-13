<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    
    String nombre = (String) session.getAttribute("nombreUsuario");
    String tipo   = (String) session.getAttribute("tipoUsuario");
    Usuario ulog  = (Usuario) session.getAttribute("usuarioLogueado");
    boolean esAdmin   = "ADMIN".equalsIgnoreCase(tipo);
    boolean esDocente = "DOCENTE".equalsIgnoreCase(tipo);
    boolean esEst     = "ESTUDIANTE".equalsIgnoreCase(tipo);
    
    

    // Admin attrs
    int totalLibros  = request.getAttribute("totalLibros")!=null?(int)request.getAttribute("totalLibros"):0;
    int librosDisp   = request.getAttribute("librosDisponibles")!=null?(int)request.getAttribute("librosDisponibles"):0;
    int totalUsu     = request.getAttribute("totalUsuarios")!=null?(int)request.getAttribute("totalUsuarios"):0;
    int prestActivos = request.getAttribute("prestamosActivos")!=null?(int)request.getAttribute("prestamosActivos"):0;
    int multasPend   = request.getAttribute("multasPendientes")!=null?(int)request.getAttribute("multasPendientes"):0;
    int solPend      = request.getAttribute("solicitudesPendientes")!=null?(int)request.getAttribute("solicitudesPendientes"):0;
    List<Notificacion> notifs = (List<Notificacion>) request.getAttribute("notificaciones");
    List<Prestamo> ultimos = (List<Prestamo>) request.getAttribute("ultimosPrestamos");

    // Docente attrs
    List<Prestamo> prestEst = (List<Prestamo>) request.getAttribute("prestamosEstudiantes");
    List<Prestamo> misPrestDoc = (List<Prestamo>) request.getAttribute("misPrestamosDocente");
    List<Multa> misMultasDoc = (List<Multa>) request.getAttribute("misMultasDocente");

    // Estudiante attrs
    List<Prestamo> misPrest = (List<Prestamo>) request.getAttribute("misPrestamos");
    List<Multa> misMul      = (List<Multa>) request.getAttribute("misMulias");

    if(notifs==null) notifs=new ArrayList<>();
    if(ultimos==null) ultimos=new ArrayList<>();
    if(prestEst==null) prestEst=new ArrayList<>();
    if(misPrest==null) misPrest=new ArrayList<>();
    if(misMul==null) misMul=new ArrayList<>();
    if(misPrestDoc==null) misPrestDoc=new ArrayList<>();
    if(misMultasDoc==null) misMultasDoc=new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Dashboard · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<style>
/* ── MODOS DE TEMA ── */
body.modo-atardecer::before{background:linear-gradient(180deg,#1a0f2e 0%,#2d1b4e 30%,#5c3d6e 60%,#e8a87c 90%,#f4c896 100%)!important}
body.modo-atardecer .header{background:rgba(45,27,78,.9);border-color:rgba(232,168,124,.3)}
body.modo-amanecer::before{background:linear-gradient(180deg,#0f1628 0%,#1e2a4a 20%,#3d4a6e 40%,#7b8fb0 60%,#c4a87a 80%,#f5d89a 100%)!important}
body.modo-amanecer .header{background:rgba(30,42,74,.9);border-color:rgba(196,168,122,.3)}

/* ── TEMA SWITCHER ── */
.tema-switcher{display:flex;align-items:center;gap:.3rem;background:rgba(255,255,255,.08);
  border:1px solid rgba(167,139,250,.25);border-radius:25px;padding:.25rem}
.tema-btn{background:transparent;border:none;color:rgba(255,255,255,.5);padding:.3rem .6rem;
  border-radius:20px;font-size:.75rem;cursor:pointer;transition:all .2s}
.tema-btn:hover{color:rgba(255,255,255,.8)}
.tema-btn.active{background:rgba(167,139,250,.3);color:#e0d7ff}


.notif-dot{width:8px;height:8px;background:#f59e0b;border-radius:50%;display:inline-block;animation:pulse-dot 1.5s ease-in-out infinite}
@keyframes pulse-dot{0%,100%{transform:scale(1)}50%{transform:scale(1.5)}}
.mi-card{background:var(--bg-card);border:1px solid var(--border-color);border-radius:14px;padding:1.2rem;margin-bottom:.9rem;transition:all .3s}
.mi-card:hover{border-color:rgba(167,139,250,.4);transform:translateY(-3px)}
.sol-chip{display:inline-block;padding:.2rem .7rem;border-radius:20px;font-size:.75rem;font-weight:700}
.sol-pendiente{background:rgba(245,158,11,.15);color:#fcd34d;border:1px solid rgba(245,158,11,.3)}
.sol-aprobado {background:rgba(52,211,153,.15);color:#6ee7b7;border:1px solid rgba(52,211,153,.3)}
.sol-rechazado{background:rgba(239,68,68,.12);color:#fca5a5;border:1px solid rgba(239,68,68,.25)}
.bienvenida{max-width:1100px;margin:1.5rem auto;padding:0 1.5rem}
.bienvenida-card{background:linear-gradient(135deg,rgba(76,29,149,.4),rgba(124,58,237,.2));
  border:1px solid rgba(167,139,250,.25);border-radius:20px;padding:1.5rem 2rem;
  display:flex;align-items:center;gap:1.2rem;animation:fadeInLeft .5s ease}
</style>
</head>
<body>
<header class="header">
  <a href="<%= request.getContextPath() %>/inicio.jsp" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div><div class="header-sub">SENA ADSO</div></div>
  </a>
  <nav class="header-nav">
    <a href="<%= request.getContextPath() %>/dashboard" class="nav-item active">&#128200; Mi panel</a>
    <a href="<%= request.getContextPath() %>/libro" class="nav-item">&#128218; Libros</a>
    <a href="<%= request.getContextPath() %>/prestamo" class="nav-item">
      &#128203; Pr&eacute;stamos
      <% if(esAdmin && solPend>0){ %><span class="notif-dot" style="margin-left:.3rem"></span><% } %>
    </a>
    <% if(esAdmin || esEst) { %><a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a><% } %>
    <% if(esAdmin){ %><a href="<%= request.getContextPath() %>/usuario" class="nav-item">&#128101; Usuarios</a><% } %>
  </nav>
  <div class="header-user">
      <div class="tema-switcher">
      <button class="tema-btn active" data-tema="noche"     title="Noche">&#127769;</button>
      <button class="tema-btn"        data-tema="atardecer" title="Atardecer">&#127773;</button>
      <button class="tema-btn"        data-tema="amanecer"  title="Amanecer">&#127774;</button>
    </div>
    <span class="user-chip">&#129417; <%= nombre %></span>
    <span class="tipo-badge tipo-<%= tipo %>"><%= tipo %></span>
    <a href="<%= request.getContextPath() %>/usuario?accion=perfil" class="btn-logout" style="background:rgba(96,165,250,.15);border-color:rgba(96,165,250,.3);margin-right:.4rem">&#128100; Perfil</a>
    <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>
  <script>
/* ── Tema switcher con persistencia y animacion ── */
document.querySelectorAll('.tema-btn').forEach(function(btn) {
  btn.addEventListener('click', function() {
    document.querySelectorAll('.tema-btn').forEach(function(b){ b.classList.remove('active'); });
    this.classList.add('active');
    var tema = this.dataset.tema;
    document.body.classList.add('tema-transitioning');
    document.body.classList.remove('modo-atardecer', 'modo-amanecer');
    if (tema === 'atardecer') document.body.classList.add('modo-atardecer');
    else if (tema === 'amanecer') document.body.classList.add('modo-amanecer');
    localStorage.setItem('tema-biblioteca', tema);
    setTimeout(function(){ document.body.classList.remove('tema-transitioning'); }, 500);
  });
});
// Cargar tema guardado al iniciar
(function(){
  var temaGuardado = localStorage.getItem('tema-biblioteca');
  if (temaGuardado) {
    document.body.classList.remove('modo-atardecer', 'modo-amanecer');
    if (temaGuardado === 'atardecer') document.body.classList.add('modo-atardecer');
    else if (temaGuardado === 'amanecer') document.body.classList.add('modo-amanecer');
    document.querySelectorAll('.tema-btn').forEach(function(b){ b.classList.remove('active'); });
    var btn = document.querySelector('.tema-btn[data-tema="'+temaGuardado+'"]');
    if (btn) btn.classList.add('active');
  }
})();
</script>

<!-- Bienvenida -->
<div class="bienvenida">
  <div class="bienvenida-card">
    <span style="font-size:2.5rem"><%=esAdmin?"&#128737;":esDocente?"&#128218;":"&#127979;"%></span>
    <div>
      <div style="font-size:1.2rem;font-weight:800;color:var(--lila-palido)">Bienvenido, <%= nombre %></div>
      <div style="font-size:.85rem;color:var(--texto-second)">
        <%=esAdmin?"Panel de administración — acceso total":esDocente?"Panel docente — visualización y solicitudes":"Panel estudiante — tus préstamos y multas"%>
      </div>
    </div>
    <% if(esAdmin && solPend>0){ %>
    <div style="margin-left:auto;background:rgba(245,158,11,.2);border:1px solid rgba(245,158,11,.35);border-radius:12px;padding:.7rem 1.2rem;text-align:center">
      <div style="font-size:1.6rem;font-weight:900;color:#fcd34d"><%= solPend %></div>
      <div style="font-size:.72rem;color:#fcd34d">solicitud<%= solPend==1?"":"es" %> pendiente<%= solPend==1?"":"s" %></div>
    </div>
    <% } %>
  </div>
</div>

<!-- ══════════════ ADMIN VIEW ══════════════ -->
<% if(esAdmin){ %>
<div class="stats-grid">
  <div class="stat-card"><span class="stat-icon">&#128218;</span><span class="stat-num"><%= totalLibros %></span><span class="stat-label">Total libros</span></div>
  <div class="stat-card" style="animation-delay:.05s"><span class="stat-icon">&#9989;</span><span class="stat-num"><%= librosDisp %></span><span class="stat-label">Disponibles</span></div>
  <div class="stat-card" style="animation-delay:.10s"><span class="stat-icon">&#128101;</span><span class="stat-num"><%= totalUsu %></span><span class="stat-label">Usuarios</span></div>
  <div class="stat-card" style="animation-delay:.15s"><span class="stat-icon">&#128203;</span><span class="stat-num"><%= prestActivos %></span><span class="stat-label">Pr&eacute;stamos activos</span></div>
  <div class="stat-card" style="animation-delay:.20s"><span class="stat-icon">&#9201;</span><span class="stat-num" style="color:#fcd34d"><%= solPend %></span><span class="stat-label">Solicitudes</span></div>
  <div class="stat-card" style="animation-delay:.25s"><span class="stat-icon">&#128176;</span><span class="stat-num"><%= multasPend %></span><span class="stat-label">Multas pend.</span></div>
</div>

<% if(!notifs.isEmpty()){ %>
<div style="max-width:1100px;margin:1rem auto;padding:0 1.5rem">
  <div style="background:rgba(245,158,11,.1);border:1px solid rgba(245,158,11,.25);border-radius:14px;padding:1.2rem 1.5rem">
    <div style="font-weight:700;color:#fcd34d;margin-bottom:.8rem;display:flex;align-items:center;gap:.5rem">
      &#128276; Nuevas solicitudes de pr&eacute;stamo
      <span style="background:rgba(245,158,11,.3);padding:.1rem .55rem;border-radius:20px;font-size:.75rem"><%= notifs.size() %></span>
    </div>
    <% for(Notificacion n:notifs){ %>
    <div style="display:flex;align-items:center;justify-content:space-between;background:rgba(255,255,255,.04);border-radius:10px;padding:.75rem 1rem;margin-bottom:.5rem;flex-wrap:wrap;gap:.6rem">
      <div><div style="font-size:.88rem;color:var(--texto-primary);font-weight:500"><%= n.getMensaje() %></div>
           <div style="font-size:.75rem;color:var(--texto-second)">Libro: <strong><%= n.getTituloLibro() %></strong> · <%= n.getFechaStr() %></div></div>
      <div style="display:flex;gap:.5rem">
        <a href="<%= request.getContextPath() %>/prestamo?accion=aprobar&id=<%= n.getIdPrestamo() %>&idNotif=<%= n.getIdNotificacion() %>"
           style="background:rgba(52,211,153,.2);color:#34d399;border:1px solid rgba(52,211,153,.35);padding:.32rem .8rem;border-radius:8px;font-size:.82rem;font-weight:700;text-decoration:none"
           onclick="return confirm('¿Aprobar?')">&#10003; Aprobar</a>
        <a href="<%= request.getContextPath() %>/prestamo?accion=rechazar&id=<%= n.getIdPrestamo() %>&idNotif=<%= n.getIdNotificacion() %>"
           style="background:rgba(239,68,68,.15);color:#f87171;border:1px solid rgba(239,68,68,.3);padding:.32rem .8rem;border-radius:8px;font-size:.82rem;font-weight:700;text-decoration:none"
           onclick="return confirm('¿Rechazar?')">&#10005; Rechazar</a>
      </div>
    </div>
    <% } %>
  </div>
</div>
<% } %>

<div style="max-width:1100px;margin:1rem auto;padding:0 1.5rem;display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:1rem">
  <a href="<%= request.getContextPath() %>/libro?accion=nuevo" style="background:rgba(124,58,237,.15);border:1px solid rgba(167,139,250,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:var(--lila-palido);text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#128218;</div><div style="font-weight:700;font-size:.85rem">Nuevo Libro</div></a>
  <a href="<%= request.getContextPath() %>/autor?accion=nuevo" style="background:rgba(167,139,250,.12);border:1px solid rgba(167,139,250,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#c4b5fd;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#9997;&#65039;</div><div style="font-weight:700;font-size:.85rem">Nuevo Autor</div></a>
  <a href="<%= request.getContextPath() %>/editorial?accion=nuevo" style="background:rgba(6,182,212,.1);border:1px solid rgba(6,182,212,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#67e8f9;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#127968;</div><div style="font-weight:700;font-size:.85rem">Nueva Editorial</div></a>
  <a href="<%= request.getContextPath() %>/categoria?accion=nuevo" style="background:rgba(245,158,11,.1);border:1px solid rgba(245,158,11,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#fcd34d;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#127991;</div><div style="font-weight:700;font-size:.85rem">Nueva Categor&iacute;a</div></a>
  <a href="<%= request.getContextPath() %>/usuario?accion=nuevo" style="background:rgba(52,211,153,.1);border:1px solid rgba(52,211,153,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#6ee7b7;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#128101;</div><div style="font-weight:700;font-size:.85rem">Nuevo Usuario</div></a>
  <a href="<%= request.getContextPath() %>/multa" style="background:rgba(239,68,68,.1);border:1px solid rgba(239,68,68,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#fca5a5;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#128176;</div><div style="font-weight:700;font-size:.85rem">Ver Multas</div></a>
  <a href="<%= request.getContextPath() %>/prestamo" style="background:rgba(96,165,250,.1);border:1px solid rgba(96,165,250,.25);border-radius:14px;padding:1.2rem;text-decoration:none;color:#93c5fd;text-align:center;transition:all .3s;display:block" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform=''">
    <div style="font-size:2rem;margin-bottom:.5rem">&#128203;</div><div style="font-weight:700;font-size:.85rem">Pr&eacute;stamos</div></a>
</div>


<!-- ═══════ GRÁFICO DE RENDIMIENTO (solo ADMIN) ═══════ -->
<div style="max-width:1100px;margin:1.5rem auto;padding:0 1.5rem">
  <div style="background:var(--bg-card);border:1px solid var(--border-color);border-radius:18px;padding:1.5rem;animation:fadeInUp .6s ease">
    <div style="font-size:1rem;font-weight:700;color:var(--lila-palido);margin-bottom:1.2rem;display:flex;align-items:center;gap:.5rem">
      📈 Panel de Rendimiento de la Biblioteca
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:1.5rem">
      <div style="position:relative;height:250px">
        <canvas id="chartEstados"></canvas>
      </div>
      <div style="position:relative;height:250px">
        <canvas id="chartLibros"></canvas>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:1rem;margin-top:1.5rem">
      <div style="background:rgba(52,211,153,.08);border:1px solid rgba(52,211,153,.2);border-radius:12px;padding:1rem;text-align:center">
        <div style="font-size:1.6rem;font-weight:900;color:#34d399"><%= librosDisp %></div>
        <div style="font-size:.78rem;color:rgba(255,255,255,.5)">Libros disponibles</div>
      </div>
      <div style="background:rgba(245,158,11,.08);border:1px solid rgba(245,158,11,.2);border-radius:12px;padding:1rem;text-align:center">
        <div style="font-size:1.6rem;font-weight:900;color:#fcd34d"><%= multasPend %></div>
        <div style="font-size:.78rem;color:rgba(255,255,255,.5)">Multas pendientes</div>
      </div>
      <div style="background:rgba(96,165,250,.08);border:1px solid rgba(96,165,250,.2);border-radius:12px;padding:1rem;text-align:center">
        <div style="font-size:1.6rem;font-weight:900;color:#93c5fd"><%= prestActivos %></div>
        <div style="font-size:.78rem;color:rgba(255,255,255,.5)">Préstamos activos</div>
      </div>
    </div>
  </div>
</div>
<script>
(function(){
  const opts={responsive:true,maintainAspectRatio:false,plugins:{legend:{labels:{color:'rgba(255,255,255,.7)',font:{size:12}}}}};
  // Gráfico dona: estado libros
  new Chart(document.getElementById('chartEstados'),{
    type:'doughnut',
    data:{
      labels:['Disponibles','Prestados'],
      datasets:[{data:[<%= librosDisp %>,<%= totalLibros - librosDisp %>],
        backgroundColor:['rgba(52,211,153,.7)','rgba(245,158,11,.7)'],
        borderColor:['#34d399','#f59e0b'],borderWidth:2}]
    },
    options:{...opts,plugins:{...opts.plugins,title:{display:true,text:'Estado del catálogo',color:'#c4b5fd',font:{size:13,weight:'700'}}}}
  });
  // Gráfico barras: actividad
  new Chart(document.getElementById('chartLibros'),{
    type:'bar',
    data:{
      labels:['Total libros','Disponibles','Usuarios','Préstamos','Solicitudes','Multas'],
      datasets:[{label:'Cantidad',
        data:[<%= totalLibros %>,<%= librosDisp %>,<%= totalUsu %>,<%= prestActivos %>,<%= solPend %>,<%= multasPend %>],
        backgroundColor:['rgba(124,58,237,.6)','rgba(52,211,153,.6)','rgba(96,165,250,.6)','rgba(245,158,11,.6)','rgba(167,139,250,.6)','rgba(239,68,68,.6)'],
        borderRadius:8}]
    },
    options:{...opts,
      plugins:{...opts.plugins,title:{display:true,text:'Actividad general',color:'#c4b5fd',font:{size:13,weight:'700'}}},
      scales:{x:{ticks:{color:'rgba(255,255,255,.5)'},grid:{color:'rgba(255,255,255,.05)'}},
               y:{ticks:{color:'rgba(255,255,255,.5)'},grid:{color:'rgba(255,255,255,.05)'}}}}
  });
  
})();
</script>
<!-- ══════════════ DOCENTE VIEW ══════════════ -->
<% } else if(esDocente){ %>
<div style="max-width:1100px;margin:1rem auto;padding:0 1.5rem">
  
  <!-- Estadísticas rápidas del docente -->
  <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:1rem;margin-bottom:1.5rem">
    <div class="stat-card" style="padding:1rem">
      <span class="stat-icon" style="font-size:1.3rem">&#128218;</span>
      <span class="stat-num" style="font-size:1.3rem"><%= librosDisp %></span>
      <span class="stat-label" style="font-size:.7rem">Disponibles</span>
    </div>
    <div class="stat-card" style="padding:1rem;animation-delay:.05s">
      <span class="stat-icon" style="font-size:1.3rem">&#128203;</span>
      <span class="stat-num" style="font-size:1.3rem"><%= misPrestDoc.size() %></span>
      <span class="stat-label" style="font-size:.7rem">Mis Pr&eacute;stamos</span>
    </div>
    <div class="stat-card" style="padding:1rem;animation-delay:.1s">
      <span class="stat-icon" style="font-size:1.3rem">&#128176;</span>
      <span class="stat-num" style="font-size:1.3rem;color:<%= misMultasDoc.isEmpty() ? "#6ee7b7" : "#fcd34d" %>"><%= misMultasDoc.size() %></span>
      <span class="stat-label" style="font-size:.7rem">Mis Multas</span>
    </div>
    <div class="stat-card" style="padding:1rem;animation-delay:.15s">
      <span class="stat-icon" style="font-size:1.3rem">&#128101;</span>
      <span class="stat-num" style="font-size:1.3rem"><%= prestEst.size() %></span>
      <span class="stat-label" style="font-size:.7rem">Estudiantes</span>
    </div>
  </div>

  <!-- MIS MULTAS (arriba) -->
  <% if(!misMultasDoc.isEmpty()){ %>
  <div style="background:rgba(245,158,11,.1);border:1px solid rgba(245,158,11,.3);border-radius:16px;padding:1.2rem;margin-bottom:1.5rem">
    <div style="font-weight:700;color:#fcd34d;margin-bottom:.8rem;display:flex;align-items:center;gap:.5rem">
      &#128176; Mis multas pendientes
      <span style="background:rgba(245,158,11,.3);padding:.15rem .6rem;border-radius:20px;font-size:.75rem"><%= misMultasDoc.size() %></span>
    </div>
    <% for(Multa m:misMultasDoc){ %>
    <div class="mi-card" style="border-left:3px solid <%= "PENDIENTE".equals(m.getEstado())?"#f59e0b":"#34d399" %>;margin-bottom:.6rem">
      <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:.5rem">
        <div>
          <div style="font-weight:700;color:<%= "PENDIENTE".equals(m.getEstado())?"#fcd34d":"#6ee7b7" %>"><%= m.getMontoFormateado() %></div>
          <div style="font-size:.8rem;color:var(--texto-second)">Libro: <%= m.getTituloLibro() %> &middot; Generada: <%= m.getFechaGeneracionStr() %></div>
        </div>
        <span class="chip <%= "PAGADA".equals(m.getEstado())?"chip-pagada":"chip-pendiente" %>"><%= m.getEstado() %></span>
      </div>
    </div>
    <% } %>
  </div>
  <% } else { %>
  <div style="background:rgba(52,211,153,.08);border:1px solid rgba(52,211,153,.2);border-radius:12px;padding:.8rem 1rem;text-align:center;color:#6ee7b7;font-size:.85rem;margin-bottom:1.5rem">
    &#10003; No tienes multas pendientes. &#127881;
  </div>
  <% } %>

  <!-- MIS PRÉSTAMOS -->
  <% if(!misPrestDoc.isEmpty()){ %>
  <div style="background:rgba(96,165,250,.08);border:1px solid rgba(96,165,250,.2);border-radius:16px;padding:1.2rem;margin-bottom:1.5rem">
    <div style="font-weight:700;color:#93c5fd;margin-bottom:.8rem;display:flex;align-items:center;gap:.5rem">
      &#128218; Mis pr&eacute;stamos activos
      <span style="background:rgba(96,165,250,.3);padding:.15rem .6rem;border-radius:20px;font-size:.75rem"><%= misPrestDoc.size() %></span>
    </div>
    <% for(Prestamo pd:misPrestDoc){ String clsSolD=pd.isPendiente()?"sol-pendiente":pd.isAprobado()?"sol-aprobado":"sol-rechazado"; %>
    <div class="mi-card" style="margin-bottom:.6rem">
      <div style="display:flex;align-items:flex-start;justify-content:space-between;flex-wrap:wrap;gap:.6rem">
        <div>
          <div style="font-weight:700;font-size:.95rem;color:var(--lila-palido)">&#128218; <%= pd.getTituloLibro() %></div>
          <div style="font-size:.8rem;color:var(--texto-second);margin-top:.2rem">
            Prestado: <%= pd.getFechaPrestamoStr() %> &middot; Vence: <%= pd.getFechaDevEsperadaStr() %>
          </div>
        </div>
        <div style="display:flex;gap:.5rem;flex-direction:column;align-items:flex-end">
          <span class="sol-chip <%= clsSolD %>">
            <%= pd.isPendiente() ? "&#9201; Pendiente" : pd.isAprobado() ? "&#10003; Aprobado" : "&#10005; Rechazado" %>
          </span>
          <% if(!pd.isPendiente()){ %><span class="chip <%= pd.isVencido()?"chip-vencido":"DEVUELTO".equals(pd.getEstado())?"chip-devuelto":"chip-activo" %>"><%= pd.isVencido()?"VENCIDO":pd.getEstado() %></span><% } %>
        </div>
      </div>
    </div>
    <% } %>
  </div>
  <% } %>
  
  <div style="display:flex;gap:1rem;margin-bottom:1.5rem;flex-wrap:wrap">
    <a href="<%= request.getContextPath() %>/prestamo?accion=nuevo" class="btn-primary">&#43; Solicitar pr&eacute;stamo</a>
    <a href="<%= request.getContextPath() %>/libro" class="btn-secondary">&#128218; Ver cat&aacute;logo</a>
    <a href="<%= request.getContextPath() %>/usuario?accion=perfil" class="btn-secondary">&#128100; Mi perfil</a>
  </div>

  <!-- PRÉSTAMOS DE ESTUDIANTES -->
  <div style="font-weight:700;color:var(--lila-palido);margin-bottom:.8rem;font-size:.9rem">&#128101; Pr&eacute;stamos de estudiantes (<%= prestEst.size() %>)</div>
  <% if(prestEst.isEmpty()){ %>
  <div class="empty-state" style="padding:2rem"><span class="empty-icon" style="font-size:2.5rem">&#128203;</span><h3>Sin pr&eacute;stamos activos de estudiantes</h3></div>
  <% } else { %>
  <div class="table-wrapper">
  <table class="data-table"><thead><tr><th>#</th><th>Libro</th><th>Estudiante</th><th>Vence</th><th>Solicitud</th><th>Estado</th></tr></thead>
  <tbody>
  <% for(Prestamo p:prestEst){ String clsSol="PENDIENTE".equals(p.getEstadoSolicitud())?"sol-pendiente":"APROBADO".equals(p.getEstadoSolicitud())?"sol-aprobado":"sol-rechazado"; %>
  <tr>
    <td class="cell-id"><%= p.getIdPrestamo() %></td>
    <td style="font-weight:600"><%= p.getTituloLibro() %></td>
    <td><%= p.getNombreUsuario() %><br><small style="color:var(--texto-second)"><%= p.getDocumentoUsuario() %></small></td>
    <td style="font-size:.82rem"><%= p.getFechaDevEsperadaStr() %></td>
    <td><span class="sol-chip sol-<%= p.getEstadoSolicitud().toLowerCase() %>"><%= p.getEstadoSolicitud() %></span></td>
    <td><span class="chip <%= p.isVencido()?"chip-vencido":"DEVUELTO".equals(p.getEstado())?"chip-devuelto":"chip-activo" %>"><%= p.isVencido()?"VENCIDO":p.getEstado() %></span></td>
  </tr>
  <% } %>
  </tbody></table></div>
  <% } %>
</div>

<!-- ══════════════ ESTUDIANTE VIEW ══════════════ -->
<% } else { %>
<div style="max-width:900px;margin:1rem auto;padding:0 1.5rem">

  <div style="font-weight:700;color:var(--lila-palido);margin-bottom:.8rem;display:flex;align-items:center;justify-content:space-between">
    <span>&#128203; Mis pr&eacute;stamos (<%= misPrest.size() %>)</span>
    <a href="<%= request.getContextPath() %>/prestamo?accion=nuevo" class="btn-primary btn-sm" style="font-size:.8rem;padding:.4rem 1rem">&#43; Solicitar</a>
  </div>

  <% if(misPrest.isEmpty()){ %>
  <div class="empty-state" style="padding:2rem"><span class="empty-icon" style="font-size:2.5rem">&#128203;</span><h3>No tienes pr&eacute;stamos</h3><p>Solicita un libro del cat&aacute;logo.</p></div>
  <% } else { for(Prestamo p:misPrest){ String clsSol=p.isPendiente()?"sol-pendiente":p.isAprobado()?"sol-aprobado":"sol-rechazado"; %>
  <div class="mi-card">
    <div style="display:flex;align-items:flex-start;justify-content:space-between;flex-wrap:wrap;gap:.6rem">
      <div>
        <div style="font-weight:700;font-size:1rem;color:var(--lila-palido)">&#128218; <%= p.getTituloLibro() %></div>
        <div style="font-size:.82rem;color:var(--texto-second);margin-top:.25rem">
          Prestado: <%= p.getFechaPrestamoStr() %> &middot; Vence: <%= p.getFechaDevEsperadaStr() %>
        </div>
      </div>
      <div style="display:flex;gap:.5rem;flex-direction:column;align-items:flex-end">
        <span class="sol-chip <%= clsSol %>">
          <%= p.isPendiente() ? "&#9201; Pendiente de aprobaci\u00f3n" : p.isAprobado() ? "&#10003; Aprobado" : "&#10005; Rechazado" %>
        </span>
        <% if(!p.isPendiente()){ %><span class="chip <%= p.isVencido()?"chip-vencido":"DEVUELTO".equals(p.getEstado())?"chip-devuelto":"chip-activo" %>"><%= p.isVencido()?"VENCIDO":p.getEstado() %></span><% } %>
      </div>
    </div>
    <% if(p.isPendiente()){ %>
    <div style="margin-top:.6rem;background:rgba(245,158,11,.08);border-radius:8px;padding:.6rem .9rem;font-size:.82rem;color:#fcd34d;border-left:3px solid #f59e0b">
      &#128276; Tu solicitud est&aacute; siendo revisada por el bibliotecario. Te notificaremos pronto.
    </div>
    <% } %>
  </div>
  <% } } %>

  <div style="font-weight:700;color:var(--lila-palido);margin:1.5rem 0 .8rem">&#128176; Mis multas (<%= misMul.size() %>)</div>
  <% if(misMul.isEmpty()){ %>
  <div style="background:rgba(52,211,153,.08);border:1px solid rgba(52,211,153,.2);border-radius:12px;padding:1rem;text-align:center;color:#6ee7b7;font-size:.88rem">
    &#10003; &nbsp;No tienes multas pendientes. &#127881;
  </div>
  <% } else { for(Multa m:misMul){ %>
  <div class="mi-card" style="border-left:3px solid <%= "PENDIENTE".equals(m.getEstado())?"#f59e0b":"#34d399" %>">
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:.5rem">
      <div>
        <div style="font-weight:700;color:<%= "PENDIENTE".equals(m.getEstado())?"#fcd34d":"#6ee7b7" %>"><%= m.getMontoFormateado() %></div>
        <div style="font-size:.8rem;color:var(--texto-second)">Libro: <%= m.getTituloLibro() %> &middot; Generada: <%= m.getFechaGeneracionStr() %></div>
      </div>
      <span class="chip <%= "PAGADA".equals(m.getEstado())?"chip-pagada":"chip-pendiente" %>"><%= m.getEstado() %></span>
    </div>
  </div>
  <% } } %>
</div>
<% } %>

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script type="text/javascript">var Tawk_API=Tawk_API||{},Tawk_LoadStart=new Date();(function(){var s1=document.createElement("script"),s0=document.getElementsByTagName("script")[0];s1.async=true;s1.src='https://embed.tawk.to/YOUR_TAWK_PROPERTY_ID/YOUR_WIDGET_ID';s1.charset='UTF-8';s1.setAttribute('crossorigin','*');s0.parentNode.insertBefore(s1,s0);})();</script>

<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body></html>