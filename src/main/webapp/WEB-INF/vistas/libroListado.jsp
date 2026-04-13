<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    List<Libro> libros = (List<Libro>) request.getAttribute("libros");
    String exito  = (String) request.getAttribute("exito");
    String error  = (String) request.getAttribute("error");
    String query  = (String) request.getAttribute("queryBusqueda");
    String tipo   = (String) session.getAttribute("tipoUsuario");
    String nombre = (String) session.getAttribute("nombreUsuario");
    boolean logueado = (nombre != null && !nombre.isEmpty());
    boolean esAdmin  = "ADMIN".equalsIgnoreCase(tipo);
    if (tipo   == null) tipo   = "";
    if (nombre == null) nombre = "";
    if (libros == null) libros = new ArrayList<>();
    if (query  == null) query  = "";
    java.util.Set<String> categoriasUnicas = new java.util.LinkedHashSet<>();
    for (Libro lf : libros) { if (lf.getNombreCategoria()!=null) categoriasUnicas.add(lf.getNombreCategoria()); }
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Catálogo de Libros · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<style>
/* ── MODO ATARDECER ── */
body.modo-atardecer{--bg-main:linear-gradient(180deg,#1a0f2e 0%,#2d1b4e 30%,#5c3d6e 60%,#e8a87c 90%,#f4c896 100%)}
body.modo-atardecer::before{background:linear-gradient(180deg,#1a0f2e 0%,#2d1b4e 30%,#5c3d6e 60%,#e8a87c 90%,#f4c896 100%)!important}
body.modo-atardecer .header{background:rgba(45,27,78,.9);border-color:rgba(232,168,124,.3)}
body.modo-atardecer .action-bar{background:rgba(45,27,78,.7);border-color:rgba(232,168,124,.2)}
body.modo-atardecer .lib-card{background:rgba(45,27,78,.9);border-color:rgba(232,168,124,.25)}
body.modo-atardecer .lib-titulo{color:#ffeedd}
body.modo-atardecer .lib-cat{background:rgba(232,168,124,.2);color:#fcd34d}
body.modo-atardecer .footer{background:rgba(45,27,78,.8);color:#e8a87c}
body.modo-atardecer .page-title{color:#ffeedd}
body.modo-atardecer .modal-box{background:linear-gradient(135deg,rgba(45,27,78,.97),rgba(30,15,50,.97))}
body.modo-atardecer .modal-titulo{color:#ffeedd}
body.modo-atardecer .modal-autor{color:#e8a87c}
body.modo-atardecer .modal-desc{color:rgba(255,238,221,.7)}
body.modo-atardecer .modal-meta-item{background:rgba(232,168,124,.1)}
body.modo-atardecer .modal-meta-label{color:rgba(255,238,221,.5)}
body.modo-atardecer .modal-meta-val{color:#ffeedd}
body.modo-atardecer .table-wrapper{background:rgba(45,27,78,.85)}
body.modo-atardecer .data-table thead{background:linear-gradient(135deg,rgba(92,61,110,.8),rgba(232,168,124,.4))}

/* ── MODO AMANECER ── */
body.modo-amanecer{--bg-main:linear-gradient(180deg,#0f1628 0%,#1e2a4a 20%,#3d4a6e 40%,#7b8fb0 60%,#c4a87a 80%,#f5d89a 100%)}
body.modo-amanecer::before{background:linear-gradient(180deg,#0f1628 0%,#1e2a4a 20%,#3d4a6e 40%,#7b8fb0 60%,#c4a87a 80%,#f5d89a 100%)!important}
body.modo-amanecer .header{background:rgba(30,42,74,.9);border-color:rgba(196,168,122,.3)}
body.modo-amanecer .action-bar{background:rgba(30,42,74,.7);border-color:rgba(196,168,122,.2)}
body.modo-amanecer .lib-card{background:rgba(30,42,74,.9);border-color:rgba(196,168,122,.25)}
body.modo-amanecer .lib-titulo{color:#fff5e6}
body.modo-amanecer .lib-cat{background:rgba(196,168,122,.2);color:#f5d89a}
body.modo-amanecer .footer{background:rgba(30,42,74,.8);color:#c4a87a}
body.modo-amanecer .page-title{color:#fff5e6}
body.modo-amanecer .modal-box{background:linear-gradient(135deg,rgba(30,42,74,.97),rgba(15,22,40,.97))}
body.modo-amanecer .modal-titulo{color:#fff5e6}
body.modo-amanecer .modal-autor{color:#c4a87a}
body.modo-amanecer .modal-desc{color:rgba(255,245,230,.7)}
body.modo-amanecer .modal-meta-item{background:rgba(196,168,122,.1)}
body.modo-amanecer .modal-meta-label{color:rgba(255,245,230,.5)}
body.modo-amanecer .modal-meta-val{color:#fff5e6}
body.modo-amanecer .table-wrapper{background:rgba(30,42,74,.85)}
body.modo-amanecer .data-table thead{background:linear-gradient(135deg,rgba(61,74,110,.8),rgba(196,168,122,.4))}

/* ── TEMA SWITCHER ── */
.tema-switcher{display:flex;align-items:center;gap:.3rem;background:rgba(255,255,255,.08);
  border:1px solid rgba(167,139,250,.25);border-radius:25px;padding:.25rem}
.tema-btn{background:transparent;border:none;color:rgba(255,255,255,.5);padding:.3rem .6rem;
  border-radius:20px;font-size:.75rem;cursor:pointer;transition:all .2s}
.tema-btn:hover{color:rgba(255,255,255,.8)}
.tema-btn.active{background:rgba(167,139,250,.3);color:#e0d7ff}

/* ── BÚHO PEQUEÑO (esquina) ── */
.mini-buho{position:fixed;bottom:90px;right:16px;z-index:50;cursor:pointer;
  animation:mini-float 3s ease-in-out infinite;filter:drop-shadow(0 4px 12px rgba(124,58,237,.4));
  font-size:2rem;transition:transform .2s;user-select:none}
.mini-buho:hover{transform:scale(1.2) rotate(-8deg)}
@keyframes mini-float{0%,100%{transform:translateY(0)}50%{transform:translateY(-7px)}}
.mini-buho-tip{position:fixed;bottom:130px;right:16px;background:rgba(30,10,80,.95);
  border:1px solid rgba(167,139,250,.3);border-radius:12px;padding:.5rem .9rem;
  font-size:.76rem;color:#c4b5fd;white-space:nowrap;z-index:51;
  opacity:0;transition:opacity .3s;pointer-events:none}
.mini-buho:hover ~ .mini-buho-tip{opacity:1}

/* ── TARJETAS ── */
.btn-vista{background:rgba(255,255,255,.06);border:1px solid rgba(167,139,250,.2);color:rgba(255,255,255,.6);
  padding:.4rem .7rem;border-radius:8px;cursor:pointer;font-size:.85rem;transition:all .2s}
.btn-vista.active{background:rgba(124,58,237,.3);border-color:#a78bfa;color:#c4b5fd}
.libros-cards-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:1.2rem;
  max-width:1200px;margin:0 auto;padding:0 1.5rem}

.lib-card{background:var(--bg-card);border:1px solid var(--border-color);border-radius:16px;overflow:hidden;
  transition:all .4s cubic-bezier(.34,1.2,.64,1);cursor:pointer;position:relative;
  animation:cardFadeIn .45s ease both}
.lib-card:hover{transform:translateY(-9px) scale(1.02);border-color:rgba(167,139,250,.5);
  box-shadow:0 18px 45px rgba(124,58,237,.28)}
.lib-portada{width:100%;height:200px;object-fit:cover;transition:transform .45s ease}
.lib-card:hover .lib-portada{transform:scale(1.06)}
.lib-portada-fb{width:100%;height:200px;background:linear-gradient(135deg,#4c1d95,#7c3aed);
  display:flex;align-items:center;justify-content:center;font-size:3.5rem}
.lib-body{padding:.9rem}
.lib-titulo{font-weight:700;font-size:.88rem;color:#e0d7ff;margin-bottom:.25rem;
  display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;line-height:1.3}
.lib-autor{font-size:.75rem;color:rgba(167,139,250,.8);margin-bottom:.35rem}
.lib-cat{font-size:.68rem;background:rgba(124,58,237,.2);color:#c4b5fd;padding:.12rem .5rem;border-radius:20px;display:inline-block;margin-bottom:.4rem}
.lib-footer{display:flex;justify-content:space-between;align-items:center}
.lib-chip-d{background:rgba(52,211,153,.12);color:#34d399;border:1px solid rgba(52,211,153,.25);padding:.12rem .55rem;border-radius:20px;font-size:.68rem;font-weight:700}
.lib-chip-p{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.25);padding:.12rem .55rem;border-radius:20px;font-size:.68rem;font-weight:700}
@keyframes cardFadeIn{from{opacity:0;transform:translateY(18px)}to{opacity:1;transform:translateY(0)}}

/* Botón info card */
.lib-btn-info{position:absolute;top:.6rem;right:.6rem;background:rgba(0,0,0,.55);color:#fff;border:none;
  width:28px;height:28px;border-radius:50%;font-size:.8rem;cursor:pointer;transition:all .2s;
  display:flex;align-items:center;justify-content:center;opacity:0;z-index:5}
.lib-card:hover .lib-btn-info{opacity:1}
.lib-btn-info:hover{background:rgba(124,58,237,.8);transform:scale(1.1)}

/* ── MODAL DETALLE LIBRO ── */
.modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(12px);
  z-index:500;display:none;align-items:center;justify-content:center;padding:1.5rem}
.modal-overlay.active{display:flex;animation:modalFadeIn .35s ease}
@keyframes modalFadeIn{from{opacity:0;transform:scale(.92)}to{opacity:1;transform:scale(1)}}
.modal-box{background:linear-gradient(135deg,rgba(28,10,75,.97),rgba(15,5,45,.97));
  border:1px solid rgba(167,139,250,.3);border-radius:24px;max-width:700px;width:100%;
  max-height:90vh;overflow-y:auto;position:relative;box-shadow:0 40px 100px rgba(0,0,0,.7)}
.modal-box::-webkit-scrollbar{width:5px}
.modal-box::-webkit-scrollbar-thumb{background:rgba(167,139,250,.3);border-radius:3px}
.modal-cerrar{position:absolute;top:1rem;right:1rem;background:rgba(255,255,255,.1);border:none;
  color:#fff;width:36px;height:36px;border-radius:50%;cursor:pointer;font-size:1.1rem;
  transition:all .25s;z-index:10;display:flex;align-items:center;justify-content:center}
.modal-cerrar:hover{background:rgba(239,68,68,.35);transform:rotate(90deg) scale(1.1)}
.modal-contenido{display:flex;gap:1.5rem;padding:2rem;flex-wrap:wrap}
.modal-portada{width:175px;min-width:175px;height:235px;object-fit:cover;border-radius:14px;
  box-shadow:0 10px 35px rgba(0,0,0,.5)}
.modal-portada-fb{width:175px;min-width:175px;height:235px;background:linear-gradient(135deg,#4c1d95,#7c3aed);
  border-radius:14px;display:flex;align-items:center;justify-content:center;font-size:5rem}
.modal-datos{flex:1;min-width:200px}
.modal-titulo{font-size:1.3rem;font-weight:800;color:#e0d7ff;margin-bottom:.35rem;line-height:1.3}
.modal-autor{color:#a78bfa;font-size:.92rem;margin-bottom:.85rem}
.modal-chips{display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1rem}
.modal-chip{padding:.2rem .75rem;border-radius:20px;font-size:.72rem;font-weight:700}
.mc-cat{background:rgba(124,58,237,.2);color:#c4b5fd;border:1px solid rgba(124,58,237,.3)}
.mc-ed{background:rgba(59,130,246,.15);color:#93c5fd;border:1px solid rgba(59,130,246,.25)}
.mc-anio{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.25)}
.modal-desc{color:rgba(255,255,255,.72);font-size:.88rem;line-height:1.75;margin-bottom:1rem;
  background:rgba(255,255,255,.03);border-radius:12px;padding:.9rem 1rem;
  border:1px solid rgba(255,255,255,.06)}
.modal-meta{display:grid;grid-template-columns:1fr 1fr;gap:.6rem;margin-bottom:1.2rem}
.modal-meta-item{background:rgba(255,255,255,.04);border-radius:12px;padding:.55rem .8rem;border:1px solid rgba(255,255,255,.06)}
.modal-meta-label{font-size:.68rem;color:rgba(255,255,255,.4);text-transform:uppercase;letter-spacing:.5px}
.modal-meta-val{font-size:.88rem;color:#e0d7ff;font-weight:600;margin-top:.1rem}
.modal-estado{padding:.4rem 1rem;border-radius:20px;font-size:.82rem;font-weight:700;display:inline-block;margin-bottom:1.2rem}
.modal-estado-d{background:rgba(52,211,153,.12);color:#34d399;border:1px solid rgba(52,211,153,.25)}
.modal-estado-p{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.25)}
.modal-btn-prest{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.65rem 1.5rem;
  border-radius:20px;font-size:.88rem;font-weight:700;text-decoration:none;transition:all .3s;
  border:none;cursor:pointer;box-shadow:0 6px 20px rgba(124,58,237,.35);display:inline-flex;align-items:center;gap:.4rem}
.modal-btn-prest:hover{transform:translateY(-3px) scale(1.03);box-shadow:0 10px 30px rgba(124,58,237,.55);color:#fff}
.modal-btn-cat{background:rgba(255,255,255,.08);color:#e0d7ff;padding:.6rem 1.2rem;
  border-radius:20px;font-size:.85rem;font-weight:600;text-decoration:none;transition:all .25s;
  border:1px solid rgba(255,255,255,.15)}
.modal-btn-cat:hover{background:rgba(255,255,255,.15);color:#fff}

/* ── Modales notificacion (éxito/error) ── */
.urb-modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:flex;align-items:center;justify-content:center;padding:1.5rem;
  animation:fadeIn .3s ease}
@keyframes fadeIn{from{opacity:0}to{opacity:1}}
@keyframes bounceIn{0%{transform:scale(.5);opacity:0}60%{transform:scale(1.08)}100%{transform:scale(1);opacity:1}}
@keyframes checkPop{0%{transform:scale(0)}50%{transform:scale(1.3)}100%{transform:scale(1)}}
.urb-modal-exito{background:linear-gradient(135deg,rgba(30,60,30,.98),rgba(15,40,25,.98));
  border:2px solid rgba(52,211,153,.4);border-radius:24px;max-width:420px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1)}
.urb-modal-error{background:linear-gradient(135deg,rgba(60,20,30,.98),rgba(40,15,25,.98));
  border:2px solid rgba(239,68,68,.4);border-radius:24px;max-width:420px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1)}
.urb-icon{width:76px;height:76px;border-radius:50%;display:flex;align-items:center;justify-content:center;
  margin:0 auto 1.1rem;font-size:2.2rem;color:#fff;animation:checkPop .6s ease .2s both}
.urb-icon.e{background:linear-gradient(135deg,#34d399,#10b981)}
.urb-icon.err{background:linear-gradient(135deg,#ef4444,#dc2626)}
.urb-t{font-size:1.4rem;font-weight:800;margin-bottom:.5rem}
.urb-t.e{color:#6ee7b7}.urb-t.err{color:#fca5a5}
.urb-msg{color:rgba(255,255,255,.8);font-size:.95rem;line-height:1.6;margin-bottom:1.5rem}
.urb-btn{border:none;padding:.75rem 2rem;border-radius:25px;font-size:.95rem;font-weight:700;cursor:pointer;transition:all .3s}
.urb-btn.e{background:linear-gradient(135deg,#10b981,#34d399);color:#fff}
.urb-btn.e:hover{transform:translateY(-3px)}
.urb-btn.err{background:linear-gradient(135deg,#dc2626,#ef4444);color:#fff}
.urb-btn.err:hover{transform:translateY(-3px)}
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
    <a href="<%= request.getContextPath() %>/libro" class="nav-item active">&#128218; Libros</a>
    <% if (logueado) { %>
    <a href="<%= request.getContextPath() %>/prestamo" class="nav-item">&#128203; Pr&eacute;stamos</a>
    <a href="<%= request.getContextPath() %>/multa" class="nav-item">&#128176; Multas</a>
    <% if (esAdmin) { %><a href="<%= request.getContextPath() %>/usuario" class="nav-item">&#128101; Usuarios</a><% } %>
    <% } %>
  </nav>
  <div class="header-user">
    <div class="tema-switcher">
      <button class="tema-btn active" data-tema="noche" title="Modo Noche">&#127769;</button>
      <button class="tema-btn" data-tema="atardecer" title="Modo Atardecer">&#127773;</button>
      <button class="tema-btn" data-tema="amanecer" title="Modo Amanecer">&#127774;</button>
    </div>
    <% if (logueado) { %>
    <span class="user-chip">&#129417; <%= nombre %></span>
    <span class="tipo-badge tipo-<%= tipo %>"><%= tipo %></span>
    <a href="<%= request.getContextPath() %>/usuario?accion=perfil" class="btn-logout" style="background:rgba(96,165,250,.15);border-color:rgba(96,165,250,.3);margin-right:.3rem">&#128100;</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
    <% } else { %>
    <a href="<%= request.getContextPath() %>/login" class="btn-logout" style="background:linear-gradient(135deg,#7c3aed,#a855f7);border-color:transparent">Ingresar</a>
    <% } %>
  </div>
</header>

<div class="action-bar" style="flex-direction:column;align-items:flex-start;gap:.8rem">
  <div style="display:flex;justify-content:space-between;width:100%;align-items:center;flex-wrap:wrap;gap:.5rem">
    <h1 class="page-title">&#128218; Cat&aacute;logo de Libros
      <span style="font-size:.85rem;background:rgba(167,139,250,.2);padding:.15rem .65rem;border-radius:20px;margin-left:.4rem" id="contador"><%= libros.size() %></span>
    </h1>
    <div style="display:flex;gap:.5rem;align-items:center">
      <button onclick="setVista('cards')" id="btn-cards" class="btn-vista active" title="Vista tarjetas">&#9646;&#9646;&#9646;</button>
      <button onclick="setVista('tabla')" id="btn-tabla" class="btn-vista" title="Vista tabla">&#9776;</button>
      <% if (esAdmin) { %><a href="<%= request.getContextPath() %>/libro?accion=nuevo" class="btn-primary">&#43; Nuevo</a><% } %>
    </div>
  </div>
  <div style="display:flex;gap:.7rem;flex-wrap:wrap;width:100%;align-items:center">
    <div style="position:relative;flex:1;min-width:200px">
      <span style="position:absolute;left:.8rem;top:50%;transform:translateY(-50%);color:rgba(167,139,250,.6);font-size:.9rem">&#128269;</span>
      <input type="text" id="filtroQ" placeholder="Buscar por t&iacute;tulo, autor o ISBN..." oninput="filtrarLibros()"
        style="width:100%;padding:.6rem .9rem .6rem 2.2rem;background:rgba(255,255,255,.05);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.88rem;outline:none;transition:border-color .2s"
        onfocus="this.style.borderColor='#a78bfa'" onblur="this.style.borderColor='rgba(167,139,250,.25)'">
    </div>
    <select id="filtroEst" onchange="filtrarLibros()" style="padding:.6rem 1rem;background:rgba(30,10,80,.8);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.88rem;outline:none;cursor:pointer">
      <option value="">Todos los estados</option>
      <option value="disponible">&#9989; Disponibles</option>
      <option value="prestado">&#128203; Prestados</option>
    </select>
    <select id="filtroCat" onchange="filtrarLibros()" style="padding:.6rem 1rem;background:rgba(30,10,80,.8);border:1.5px solid rgba(167,139,250,.25);border-radius:12px;color:#e0d7ff;font-size:.88rem;outline:none;cursor:pointer">
      <option value="">Todas las categor&iacute;as</option>
      <% for (String cat : categoriasUnicas) { %>
      <option value="<%= cat %>"><%= cat %></option>
      <% } %>
    </select>
  </div>
</div>

<!-- ─── MODALES NOTIFICACIÓN ─── -->
<% if (exito != null) { %>
<div class="urb-modal-overlay" id="mExito">
  <div class="urb-modal-exito">
    <div class="urb-icon e">&#10003;</div>
    <h2 class="urb-t e">&#161;Listo!</h2>
    <p class="urb-msg"><%= exito %></p>
    <button class="urb-btn e" onclick="document.getElementById('mExito').remove()">Entendido</button>
  </div>
</div>
<script>setTimeout(()=>{const m=document.getElementById('mExito');if(m)m.remove();},5000);</script>
<% } %>
<% if (error != null) { %>
<div class="urb-modal-overlay" id="mError">
  <div class="urb-modal-error">
    <div class="urb-icon err">&#9888;</div>
    <h2 class="urb-t err">&#161;Atenci&oacute;n!</h2>
    <p class="urb-msg"><%= error %></p>
    <button class="urb-btn err" onclick="document.getElementById('mError').remove()">Entendido</button>
  </div>
</div>
<% } %>

<% if (!query.isEmpty()) { %>
<div style="max-width:1200px;margin:.5rem auto;padding:0 1.5rem;font-size:.85rem;color:var(--morado-lila)">
  Resultados para &ldquo;<strong><%= query %></strong>&rdquo;: <%= libros.size() %>
  <a href="<%= request.getContextPath() %>/libro" style="color:var(--rojo-error);margin-left:.8rem;text-decoration:none">&#10005; Limpiar</a>
</div>
<% } %>

<!-- ── VISTA CARDS ── -->
<div id="vistaCards" class="libros-cards-grid" style="padding-top:.5rem;padding-bottom:1.5rem">
<% for (int idx = 0; idx < libros.size(); idx++) {
    Libro lc = libros.get(idx);
    String portadaC = (lc.getPortadaUrl()!=null&&!lc.getPortadaUrl().isEmpty())?lc.getPortadaUrl():"";
    String autorC   = (lc.getAutores()!=null)?lc.getAutores():"—";
    String catC     = (lc.getNombreCategoria()!=null)?lc.getNombreCategoria():"";
    String editC    = (lc.getNombreEditorial()!=null)?lc.getNombreEditorial():"—";
    String descC    = (lc.getDescripcion()!=null&&!lc.getDescripcion().isEmpty())?lc.getDescripcion():"Sin descripción disponible.";
    String isbnC    = (lc.getIsbn()!=null)?lc.getIsbn():"—";
    // Escapar comillas para JS
    String descEsc  = descC.replace("'","\\'").replace("\"","&quot;").replace("\n"," ");
    String titEsc   = lc.getTitulo().replace("'","\\'").replace("\"","&quot;");
    String autorEsc = autorC.replace("'","\\'");
%>
<div class="lib-card" style="animation-delay:<%= idx*0.04 %>s"
  data-titulo="<%= lc.getTitulo().toLowerCase() %>"
  data-isbn="<%= isbnC.toLowerCase() %>"
  data-autor="<%= autorC.toLowerCase() %>"
  data-estado="<%= lc.isDisponible()?"disponible":"prestado" %>"
  data-categoria="<%= catC %>">

  <button class="lib-btn-info" onclick="abrirModal(event,
    '<%= titEsc %>','<%= autorEsc %>','<%= portadaC %>',
    '<%= catC %>','<%= editC %>','<%= lc.getAnioPublicacion() %>',
    '<%= lc.getNumeroPaginas() %>','<%= isbnC %>',
    '<%= descEsc %>',<%= lc.isDisponible() %>,<%= lc.getIdLibro() %>,
    '<%= request.getContextPath() %>')" title="Ver informaci&oacute;n">&#8505;</button>

  <% if(!portadaC.isEmpty()){ %>
  <img class="lib-portada" src="<%= portadaC %>" alt="<%= lc.getTitulo() %>"
       onerror="this.style.display='none';this.nextElementSibling.style.display='flex'"
       onclick="abrirModal(event,'<%= titEsc %>','<%= autorEsc %>','<%= portadaC %>','<%= catC %>','<%= editC %>','<%= lc.getAnioPublicacion() %>','<%= lc.getNumeroPaginas() %>','<%= isbnC %>','<%= descEsc %>',<%= lc.isDisponible() %>,<%= lc.getIdLibro() %>,'<%= request.getContextPath() %>')">
  <div class="lib-portada-fb" style="display:none" onclick="abrirModal(event,'<%= titEsc %>','<%= autorEsc %>','<%= portadaC %>','<%= catC %>','<%= editC %>','<%= lc.getAnioPublicacion() %>','<%= lc.getNumeroPaginas() %>','<%= isbnC %>','<%= descEsc %>',<%= lc.isDisponible() %>,<%= lc.getIdLibro() %>,'<%= request.getContextPath() %>')">📚</div>
  <%}else{%>
  <div class="lib-portada-fb" onclick="abrirModal(event,'<%= titEsc %>','<%= autorEsc %>','<%= portadaC %>','<%= catC %>','<%= editC %>','<%= lc.getAnioPublicacion() %>','<%= lc.getNumeroPaginas() %>','<%= isbnC %>','<%= descEsc %>',<%= lc.isDisponible() %>,<%= lc.getIdLibro() %>,'<%= request.getContextPath() %>')">📚</div>
  <%}%>

  <div class="lib-body" onclick="abrirModal(event,'<%= titEsc %>','<%= autorEsc %>','<%= portadaC %>','<%= catC %>','<%= editC %>','<%= lc.getAnioPublicacion() %>','<%= lc.getNumeroPaginas() %>','<%= isbnC %>','<%= descEsc %>',<%= lc.isDisponible() %>,<%= lc.getIdLibro() %>,'<%= request.getContextPath() %>')">
    <div class="lib-titulo"><%= lc.getTitulo() %></div>
    <div class="lib-autor">&#9998;&#65039; <%= autorC %></div>
    <div><span class="lib-cat"><%= catC %></span></div>
    <div class="lib-footer">
      <span class="<%= lc.isDisponible()?"lib-chip-d":"lib-chip-p" %>">
        <%= lc.isDisponible()?"✅ Disponible":"📤 Prestado" %>
      </span>
      <span style="font-size:.7rem;color:rgba(255,255,255,.3)"><%= lc.getAnioPublicacion()>0?lc.getAnioPublicacion():"" %></span>
    </div>
  </div>
</div>
<%}%>
</div>

<!-- ── VISTA TABLA ── -->
<main class="table-container" id="vistaTabla" style="display:none">
<% if (libros.isEmpty()) { %>
<div class="empty-state">
  <span class="empty-icon">&#128218;</span>
  <h3><%= query.isEmpty() ? "No hay libros registrados" : "No se encontraron resultados" %></h3>
  <p><%= query.isEmpty() ? "Usa el bot&oacute;n + Nuevo para agregar el primero." : "Intenta con otro t&iacute;tulo." %></p>
  <% if (esAdmin) { %><a href="<%= request.getContextPath() %>/libro?accion=nuevo" class="btn-primary" style="margin-top:1.2rem;display:inline-flex">&#43; Agregar libro</a><% } %>
</div>
<% } else { %>
<div class="table-wrapper">
<table class="data-table">
  <thead><tr>
    <th>#</th><th>Portada</th><th>T&iacute;tulo</th><th>Autor</th><th>Categor&iacute;a</th>
    <th>A&ntilde;o</th><th>Estado</th><th>Acciones</th>
  </tr></thead>
  <tbody>
  <% for (Libro l : libros) {
      String portTab = (l.getPortadaUrl()!=null&&!l.getPortadaUrl().isEmpty())?l.getPortadaUrl():"";
      String autorTab = l.getAutores()!=null?l.getAutores():"—";
      String catTab = l.getNombreCategoria()!=null?l.getNombreCategoria():"—";
      String descTab = (l.getDescripcion()!=null&&!l.getDescripcion().isEmpty())?l.getDescripcion():"";
      String titTab = l.getTitulo().replace("'","\\'").replace("\"","&quot;");
      String descTabEsc = descTab.replace("'","\\'").replace("\"","&quot;").replace("\n"," ");
  %>
  <tr data-titulo="<%= l.getTitulo().toLowerCase() %>" data-isbn="<%= l.getIsbn()!=null?l.getIsbn().toLowerCase():"" %>" data-autor="<%= autorTab.toLowerCase() %>" data-estado="<%= l.isDisponible()?"disponible":"prestado" %>" data-categoria="<%= catTab %>">
    <td class="cell-id"><%= l.getIdLibro() %></td>
    <td>
      <% if(!portTab.isEmpty()){ %>
      <img src="<%= portTab %>" style="width:40px;height:55px;object-fit:cover;border-radius:6px;box-shadow:0 2px 8px rgba(0,0,0,.4)"
           onerror="this.style.display='none';this.nextElementSibling.style.display='block'" alt="">
      <span style="display:none;font-size:1.5rem">📚</span>
      <%}else{%><span style="font-size:1.5rem">📚</span><%}%>
    </td>
    <td style="font-weight:600;max-width:180px"><%= l.getTitulo() %></td>
    <td style="font-size:.8rem;color:var(--texto-second)"><%= autorTab %></td>
    <td><%= catTab %></td>
    <td><%= l.getAnioPublicacion()>0?l.getAnioPublicacion():"—" %></td>
    <td><span class="chip <%= l.isDisponible()?"chip-disponible":"chip-prestado" %>"><%= l.isDisponible()?"Disponible":"Prestado" %></span></td>
    <td class="cell-acciones">
      <button class="btn-accion" style="background:rgba(167,139,250,.2);color:#c4b5fd" title="Ver info"
        onclick="abrirModal(event,'<%= titTab %>','<%= autorTab.replace("'","\\'") %>','<%= portTab %>','<%= catTab %>','<%= l.getNombreEditorial()!=null?l.getNombreEditorial():"—" %>','<%= l.getAnioPublicacion() %>','<%= l.getNumeroPaginas() %>','<%= l.getIsbn()!=null?l.getIsbn():"—" %>','<%= descTabEsc %>',<%= l.isDisponible() %>,<%= l.getIdLibro() %>,'<%= request.getContextPath() %>')">&#8505;</button>
      <% if (esAdmin) { %>
      <a href="<%= request.getContextPath() %>/libro?accion=editar&id=<%= l.getIdLibro() %>" class="btn-accion btn-editar" title="Editar">&#9998;</a>
      <a href="<%= request.getContextPath() %>/libro?accion=eliminar&id=<%= l.getIdLibro() %>"
         class="btn-accion btn-eliminar" title="Eliminar"
         onclick="return confirm('¿Eliminar este libro?')">&#128465;</a>
      <% } %>
    </td>
  </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>
</main>

<!-- ─── MODAL DETALLE LIBRO ─── -->
<div class="modal-overlay" id="modalLibro" onclick="if(event.target===this)cerrarModal()">
  <div class="modal-box">
    <button class="modal-cerrar" onclick="cerrarModal()">&#10005;</button>
    <div class="modal-contenido">
      <div id="mPortadaWrap"></div>
      <div class="modal-datos">
        <div class="modal-titulo" id="mTitulo"></div>
        <div class="modal-autor" id="mAutor"></div>
        <div class="modal-chips" id="mChips"></div>
        <div id="mEstado"></div>
        <div class="modal-desc" id="mDesc"></div>
        <div class="modal-meta" id="mMeta"></div>
        <div style="display:flex;gap:.7rem;flex-wrap:wrap" id="mAcciones"></div>
      </div>
    </div>
  </div>
</div>

<!-- ─── BÚHO PEQUEÑO ─── -->
<div class="mini-buho" onclick="this.style.transform='scale(1.5) rotate(360deg)';setTimeout(()=>this.style.transform='',400)" title="¡Hola! Soy el Biblibuho 🦉">
  &#129417;
</div>
<div class="mini-buho-tip">&#129417; ¡Haz clic en un libro para ver m&aacute;s info!</div>

<footer class="footer">
  <p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
// ── Vista cards/tabla ──
let vistaActual = localStorage.getItem('vistaLibros') || 'cards';
function setVista(v) {
  vistaActual = v;
  localStorage.setItem('vistaLibros', v);
  document.getElementById('vistaCards').style.display = v==='cards' ? 'grid' : 'none';
  document.getElementById('vistaTabla').style.display = v==='tabla' ? 'block' : 'none';
  document.getElementById('btn-cards').classList.toggle('active', v==='cards');
  document.getElementById('btn-tabla').classList.toggle('active', v==='tabla');
}
setVista(vistaActual);

// ── Filtrar ──
function filtrarLibros() {
  const q = (document.getElementById('filtroQ').value||'').toLowerCase();
  const est = document.getElementById('filtroEst').value;
  const cat = document.getElementById('filtroCat').value;
  let vis = 0;
  document.querySelectorAll('#vistaCards .lib-card, #vistaTabla tbody tr').forEach(el=>{
    const titulo = (el.dataset.titulo||'');
    const isbn   = (el.dataset.isbn||'');
    const autor  = (el.dataset.autor||'');
    const estado = (el.dataset.estado||'');
    const catEl  = (el.dataset.categoria||'');
    const ok = (!q || titulo.includes(q) || isbn.includes(q) || autor.includes(q))
               && (!est || estado === est)
               && (!cat || catEl === cat);
    el.style.display = ok ? '' : 'none';
    if(ok) vis++;
  });
  document.getElementById('contador').textContent = vis;
}

// ── Tema switcher (Noche/Atardecer/Amanecer) ──
document.querySelectorAll('.tema-btn').forEach(btn => {
  btn.addEventListener('click', function() {
    document.querySelectorAll('.tema-btn').forEach(b => b.classList.remove('active'));
    this.classList.add('active');
    const tema = this.dataset.tema;
    document.body.className = '';
    if (tema === 'atardecer') document.body.classList.add('modo-atardecer');
    else if (tema === 'amanecer') document.body.classList.add('modo-amanecer');
    localStorage.setItem('tema-biblioteca', tema);
  });
});

// Cargar tema guardado
const temaGuardado = localStorage.getItem('tema-biblioteca');
if (temaGuardado) {
  document.querySelectorAll('.tema-btn').forEach(b => b.classList.remove('active'));
  const btnTema = document.querySelector('[data-tema="'+temaGuardado+'"]');
  if (btnTema) btnTema.classList.add('active');
  if (temaGuardado === 'atardecer') document.body.classList.add('modo-atardecer');
  else if (temaGuardado === 'amanecer') document.body.classList.add('modo-amanecer');
}

// ── Modal libro ──
function abrirModal(e, titulo, autor, portada, cat, editorial, anio, paginas, isbn, desc, disponible, idLibro, ctx) {
  e.stopPropagation();
  document.getElementById('mTitulo').textContent = titulo;
  document.getElementById('mAutor').innerHTML = '✍️ ' + autor;

  // Portada
  const pw = document.getElementById('mPortadaWrap');
  if (portada) {
    pw.innerHTML = '<img class="modal-portada" src="'+portada+'" alt="'+titulo+'" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">'
                 + '<div class="modal-portada-fb" style="display:none">📚</div>';
  } else {
    pw.innerHTML = '<div class="modal-portada-fb">📚</div>';
  }

  // Chips
  document.getElementById('mChips').innerHTML =
    (cat ? '<span class="modal-chip mc-cat">'+cat+'</span>' : '') +
    (editorial ? '<span class="modal-chip mc-ed">'+editorial+'</span>' : '') +
    (anio && anio>0 ? '<span class="modal-chip mc-anio">'+anio+'</span>' : '');

  // Estado
  document.getElementById('mEstado').innerHTML = disponible
    ? '<span class="modal-estado modal-estado-d">✅ Disponible para préstamo</span>'
    : '<span class="modal-estado modal-estado-p">📤 Actualmente prestado</span>';

  // Descripción
  document.getElementById('mDesc').textContent = desc || 'Sin descripción disponible.';

  // Metadatos
  document.getElementById('mMeta').innerHTML =
    '<div class="modal-meta-item"><div class="modal-meta-label">ISBN</div><div class="modal-meta-val">'+isbn+'</div></div>' +
    '<div class="modal-meta-item"><div class="modal-meta-label">Páginas</div><div class="modal-meta-val">'+(paginas>0?paginas+'p':'—')+'</div></div>' +
    '<div class="modal-meta-item"><div class="modal-meta-label">Editorial</div><div class="modal-meta-val">'+editorial+'</div></div>' +
    '<div class="modal-meta-item"><div class="modal-meta-label">Categoría</div><div class="modal-meta-val">'+cat+'</div></div>';

  // Acciones
  const acc = document.getElementById('mAcciones');
  let btns = '';
  if (disponible && ctx) {
    btns += '<a href="'+ctx+'/prestamo?accion=nuevo&idLibro='+idLibro+'" class="modal-btn-prest">📖 Sacar Préstamo</a>';
  }
  btns += '<a href="'+ctx+'/libro" class="modal-btn-cat">🔙 Volver al catálogo</a>';
  acc.innerHTML = btns;

  // Mostrar modal con animación suave
  const overlay = document.getElementById('modalLibro');
  overlay.classList.add('active');
  document.body.style.overflow = 'hidden';
}

function cerrarModal() {
  document.getElementById('modalLibro').classList.remove('active');
  document.body.style.overflow = '';
}

document.addEventListener('keydown', e => { if(e.key==='Escape') cerrarModal(); });

// ── Animación filas tabla ──
document.querySelectorAll('#vistaTabla tbody tr').forEach((r,i)=>{
  r.style.opacity='0'; r.style.transform='translateX(-14px)';
  setTimeout(()=>{r.style.transition='all .35s ease';r.style.opacity='1';r.style.transform='translateX(0)';},50+i*50);
});
</script>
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
