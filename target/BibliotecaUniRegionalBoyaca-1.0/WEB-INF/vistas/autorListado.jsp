<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Autor> autores = (List<Autor>) request.getAttribute("autores");
    if (autores == null) autores = new ArrayList<>();
    String exito = (String) request.getAttribute("exito");
    String error = (String) request.getAttribute("error");
    String nombre = (String) session.getAttribute("nombreUsuario");
    String tipo   = (String) session.getAttribute("tipoUsuario");
    boolean esAdmin = "ADMIN".equalsIgnoreCase(tipo);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Autores · Biblioteca URB</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        .cat-table{width:100%;border-collapse:separate;border-spacing:0 .5rem}
        .cat-table thead th{color:var(--lila-palido);font-size:.78rem;text-transform:uppercase;letter-spacing:.06em;padding:.6rem 1rem;background:transparent;border:none}
        .cat-table tbody tr{background:rgba(30,10,80,.55);border-radius:12px;transition:background .2s}
        .cat-table tbody tr:hover{background:rgba(124,58,237,.18)}
        .cat-table tbody td{padding:.85rem 1rem;vertical-align:middle;border:none;color:#e0d7ff;font-size:.9rem}
        .cat-table tbody td:first-child{border-radius:12px 0 0 12px}
        .cat-table tbody td:last-child{border-radius:0 12px 12px 0}
        .badge-id{background:rgba(167,139,250,.18);color:#c4b5fd;border-radius:8px;padding:.2rem .65rem;font-size:.78rem;font-weight:700}
        .btn-accion{padding:.3rem .75rem;border-radius:8px;font-size:.8rem;font-weight:600;border:none;cursor:pointer;transition:all .2s}
        .btn-editar{background:rgba(96,165,250,.18);color:#93c5fd;border:1px solid rgba(96,165,250,.3)}
        .btn-editar:hover{background:rgba(96,165,250,.35);color:#fff}
        .btn-eliminar{background:rgba(239,68,68,.15);color:#fca5a5;border:1px solid rgba(239,68,68,.3)}
        .btn-eliminar:hover{background:rgba(239,68,68,.35);color:#fff}
        .page-header{display:flex;align-items:center;justify-content:space-between;margin-bottom:1.2rem;flex-wrap:wrap;gap:.8rem}
        .btn-nuevo{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;border:none;border-radius:12px;padding:.6rem 1.3rem;font-weight:700;font-size:.9rem;cursor:pointer;text-decoration:none;transition:all .2s}
        .btn-nuevo:hover{transform:translateY(-2px);box-shadow:0 8px 20px rgba(124,58,237,.5);color:#fff}
        .empty-state{text-align:center;padding:3rem;color:rgba(224,215,255,.4);font-size:1rem}
    </style>
</head>
<body>
<header class="header">
    <a href="<%= request.getContextPath() %>/inicio.jsp" class="header-brand">
        <span class="header-owl">&#129417;</span>
        <div><div class="header-title">Biblioteca URB</div><div class="header-sub">SENA ADSO</div></div>
    </a>
    <nav class="header-nav">
        <a href="<%= request.getContextPath() %>/inicio.jsp" class="nav-item">&#127968; Inicio</a>
        <a href="<%= request.getContextPath() %>/libro" class="nav-item">&#128218; Libros</a>
        <a href="<%= request.getContextPath() %>/prestamo" class="nav-item">&#128203; Pr&eacute;stamos</a>
        <a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a>
        <% if (esAdmin) { %>
        <a href="<%= request.getContextPath() %>/usuario" class="nav-item">&#128101; Usuarios</a>
        <% } %>
    </nav>
    <div class="header-user">
        <div class="tema-switcher">
            <button class="tema-btn active" data-tema="noche" title="Noche">&#127769;</button>
            <button class="tema-btn" data-tema="atardecer" title="Atardecer">&#127773;</button>
            <button class="tema-btn" data-tema="amanecer" title="Amanecer">&#127774;</button>
        </div>
        <span class="user-chip">&#129417; <%= nombre %></span>
        <span class="tipo-badge tipo-<%= tipo %>"><%= tipo %></span>
        <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
        <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
    </div>
</header>

<div class="action-bar compact">
    <a href="<%= request.getContextPath() %>/libro" class="btn-back">&#8592; Volver a Libros</a>
    <div style="display:flex;gap:.6rem">
        <a href="<%= request.getContextPath() %>/autor" class="btn-nuevo" style="background:linear-gradient(135deg,#7c3aed,#a855f7)">&#9998; Autores</a>
        <a href="<%= request.getContextPath() %>/editorial" class="btn-nuevo" style="background:linear-gradient(135deg,#0e7490,#06b6d4)">&#127968; Editoriales</a>
        <a href="<%= request.getContextPath() %>/categoria" class="btn-nuevo" style="background:linear-gradient(135deg,#b45309,#f59e0b)">&#127991; Categor&iacute;as</a>
    </div>
</div>

<% if (exito != null) { %><div class="alert alert-success" style="max-width:900px;margin:.6rem auto 0">&#10003; <%= exito %></div><% } %>
<% if (error  != null) { %><div class="alert alert-error"   style="max-width:900px;margin:.6rem auto 0">&#9888; <%= error  %></div><% } %>

<main class="main-container" style="max-width:960px">
    <div class="page-header">
        <h1 class="page-title" style="font-size:1.4rem;margin:0">&#9997;&#65039; Autores <span style="background:rgba(167,139,250,.2);color:#c4b5fd;border-radius:20px;padding:.1rem .7rem;font-size:.85rem;margin-left:.4rem"><%= autores.size() %></span></h1>
        <% if (esAdmin) { %>
        <a href="<%= request.getContextPath() %>/autor?accion=nuevo" class="btn-nuevo">&#43; Nuevo Autor</a>
        <% } %>
    </div>

    <% if (autores.isEmpty()) { %>
    <div class="empty-state">&#9997;&#65039; No hay autores registrados.</div>
    <% } else { %>
    <table class="cat-table">
        <thead>
            <tr>
                <th>#</th><th>Nombres</th><th>Apellidos</th><th>Nacionalidad</th><th>Fecha Nac.</th>
                <% if (esAdmin) { %><th style="text-align:right">Acciones</th><% } %>
            </tr>
        </thead>
        <tbody>
        <% for (Autor a : autores) { %>
        <tr>
            <td><span class="badge-id">#<%= a.getIdAutor() %></span></td>
            <td><strong><%= a.getNombres() != null ? a.getNombres() : "—" %></strong></td>
            <td><%= a.getApellidos() != null ? a.getApellidos() : "—" %></td>
            <td><%= a.getNacionalidad() != null && !a.getNacionalidad().isEmpty() ? a.getNacionalidad() : "—" %></td>
            <td><%= a.getFechaNacimiento() != null ? a.getFechaNacimiento().toString() : "—" %></td>
            <% if (esAdmin) { %>
            <td style="text-align:right;white-space:nowrap">
                <a href="<%= request.getContextPath() %>/autor?accion=editar&id=<%= a.getIdAutor() %>" class="btn-accion btn-editar">&#9998; </a>
                <a href="<%= request.getContextPath() %>/autor?accion=eliminar&id=<%= a.getIdAutor() %>"
                   onclick="return confirm('¿Eliminar el autor <%= a.getNombreCompleto() %>?')"
                   class="btn-accion btn-eliminar">&#128465; </a>
            </td>
            <% } %>
        </tr>
        <% } %>
        </tbody>
    </table>
    <% } %>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
// Tema switcher con persistencia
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
// Cargar tema guardado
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
<div class="gatito-f" title="Biblicat" onclick="this.textContent=['🐱','😸','😺','🐈','😻'][Math.floor(Math.random()*5)]">🐱</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body>
</html>