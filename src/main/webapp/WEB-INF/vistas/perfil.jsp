<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String  nombre  = (String)  session.getAttribute("nombreUsuario");
    String  tipo    = (String)  session.getAttribute("tipoUsuario");

    if (usuario == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }

    String exito        = (String) request.getAttribute("exito");
    String error        = (String) request.getAttribute("error");
    String seccionActiva = (String) request.getAttribute("seccionActiva"); // "info" | "password"
    if (seccionActiva == null) seccionActiva = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Mi Perfil · Biblioteca URB</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
<style>
/* ── TEMAS ── */
body.modo-atardecer::before{background:linear-gradient(180deg,#1a0f2e 0%,#2d1b4e 30%,#5c3d6e 60%,#e8a87c 90%,#f4c896 100%)!important}
body.modo-atardecer .header{background:rgba(45,27,78,.9);border-color:rgba(232,168,124,.3)}
body.modo-amanecer::before{background:linear-gradient(180deg,#0f1628 0%,#1e2a4a 20%,#3d4a6e 40%,#7b8fb0 60%,#c4a87a 80%,#f5d89a 100%)!important}
body.modo-amanecer .header{background:rgba(30,42,74,.9);border-color:rgba(196,168,122,.3)}

/* ── LAYOUT ── */
.perfil-container{max-width:820px;margin:2rem auto;padding:0 1.5rem}
.perfil-card{background:var(--bg-card);border:1px solid var(--border-color);border-radius:20px;overflow:hidden;animation:fadeInUp .5s ease}

/* ── CABECERA ── */
.perfil-header{background:linear-gradient(135deg,rgba(76,29,149,.6),rgba(124,58,237,.4));padding:2rem;text-align:center}
.perfil-avatar{width:100px;height:100px;border-radius:50%;background:linear-gradient(135deg,#7c3aed,#a855f7);
  display:flex;align-items:center;justify-content:center;font-size:2.5rem;margin:0 auto 1rem;
  border:4px solid rgba(255,255,255,.2);box-shadow:0 8px 30px rgba(124,58,237,.4)}
.perfil-nombre{font-size:1.5rem;font-weight:800;color:#fff;margin-bottom:.4rem}
.perfil-tipo{display:inline-block;padding:.3rem .9rem;border-radius:20px;font-size:.8rem;font-weight:700}
.perfil-tipo.ADMIN    {background:rgba(245,158,11,.2);color:#fcd34d;border:1px solid rgba(245,158,11,.3)}
.perfil-tipo.DOCENTE  {background:rgba(52,211,153,.15);color:#6ee7b7;border:1px solid rgba(52,211,153,.25)}
.perfil-tipo.ESTUDIANTE{background:rgba(96,165,250,.15);color:#93c5fd;border:1px solid rgba(96,165,250,.25)}

/* ── TABS ── */
.perfil-tabs{display:flex;border-bottom:1px solid rgba(167,139,250,.2);background:rgba(0,0,0,.15)}
.tab-btn{flex:1;background:transparent;border:none;padding:.9rem 1rem;font-size:.9rem;font-weight:600;
  color:rgba(255,255,255,.5);cursor:pointer;transition:all .2s;border-bottom:2px solid transparent}
.tab-btn:hover{color:rgba(255,255,255,.8);background:rgba(255,255,255,.04)}
.tab-btn.active{color:#c4b5fd;border-bottom-color:#7c3aed;background:rgba(124,58,237,.08)}

/* ── PANELES ── */
.perfil-body{padding:2rem}
.tab-panel{display:none}
.tab-panel.active{display:block}

/* ── INFO ITEMS ── */
.perfil-info{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:1.2rem;margin-bottom:1.5rem}
.info-item{background:rgba(255,255,255,.04);border:1px solid rgba(255,255,255,.08);border-radius:12px;padding:1rem}
.info-label{font-size:.72rem;color:rgba(255,255,255,.5);text-transform:uppercase;letter-spacing:.5px;margin-bottom:.3rem}
.info-value{font-size:1rem;color:var(--lila-palido);font-weight:600}

/* ── FORM ITEMS ── */
.form-item{background:rgba(255,255,255,.04);border:1px solid rgba(255,255,255,.08);border-radius:12px;padding:1rem}
.form-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:1rem;margin-bottom:1.5rem}
.form-item-readonly{background:rgba(0,0,0,.15);border:1px solid rgba(255,255,255,.05);border-radius:12px;padding:1rem}
.form-item-readonly .info-label{margin-bottom:.3rem}
.form-item-readonly .info-value{font-size:.95rem}
.campo-bloqueado{font-size:.7rem;color:rgba(255,255,255,.3);margin-top:.25rem}

/* ── ACCIONES ── */
.perfil-acciones{display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;margin-top:1.5rem}

/* ── CAMPOS CONTRASEÑA ── */
.input-pw-wrap{position:relative}
.input-pw-wrap .form-control{padding-right:2.6rem}
.input-pw-wrap .pw-toggle{position:absolute;right:.75rem;top:50%;transform:translateY(-50%);
  font-size:1rem;cursor:pointer;opacity:.7;transition:opacity .2s;user-select:none;color:var(--lila-palido,#c4b5fd)}
.input-pw-wrap .pw-toggle:hover{opacity:1}
.match-msg{font-size:.78rem;margin-top:.35rem;display:none}

/* ── TEMA SWITCHER ── */
.tema-switcher{display:flex;align-items:center;gap:.3rem;background:rgba(255,255,255,.08);
  border:1px solid rgba(167,139,250,.25);border-radius:25px;padding:.25rem}
.tema-btn{background:transparent;border:none;color:rgba(255,255,255,.5);padding:.3rem .6rem;
  border-radius:20px;font-size:.75rem;cursor:pointer;transition:all .2s}
.tema-btn:hover{color:rgba(255,255,255,.8)}
.tema-btn.active{background:rgba(167,139,250,.3);color:#e0d7ff}

/* ── MODALES ── */
.urb-modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.88);backdrop-filter:blur(10px);
  z-index:1000;display:flex;align-items:center;justify-content:center;padding:1.5rem;animation:fadeIn .3s ease}
.urb-modal-exito{background:linear-gradient(135deg,rgba(30,60,30,.98),rgba(15,40,25,.98));
  border:2px solid rgba(52,211,153,.4);border-radius:24px;max-width:420px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1)}
.urb-modal-error{background:linear-gradient(135deg,rgba(60,20,30,.98),rgba(40,15,25,.98));
  border:2px solid rgba(239,68,68,.4);border-radius:24px;max-width:420px;width:100%;padding:2.5rem;
  text-align:center;animation:bounceIn .5s cubic-bezier(.34,1.4,.64,1)}
.urb-icon{width:76px;height:76px;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 1.1rem;font-size:2.2rem;color:#fff}
.urb-icon.e  {background:linear-gradient(135deg,#34d399,#10b981)}
.urb-icon.err{background:linear-gradient(135deg,#ef4444,#dc2626)}
.urb-t{font-size:1.4rem;font-weight:800;margin-bottom:.5rem}
.urb-t.e  {color:#6ee7b7}
.urb-t.err{color:#fca5a5}
.urb-msg{color:rgba(255,255,255,.8);font-size:.95rem;line-height:1.6;margin-bottom:1.5rem}
.urb-btn{border:none;padding:.75rem 2rem;border-radius:25px;font-size:.95rem;font-weight:700;cursor:pointer;transition:all .3s}
.urb-btn.e  {background:linear-gradient(135deg,#10b981,#34d399);color:#fff}
.urb-btn.err{background:linear-gradient(135deg,#dc2626,#ef4444);color:#fff}

@keyframes fadeIn   {from{opacity:0}to{opacity:1}}
@keyframes bounceIn {0%{transform:scale(.5);opacity:0}60%{transform:scale(1.08)}100%{transform:scale(1);opacity:1}}
@keyframes fadeInUp {from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
</style>
</head>
<body>

<!-- ═══ HEADER ═══ -->
<header class="header">
  <a href="<%= request.getContextPath() %>/inicio.jsp" class="header-brand">
    <span class="header-owl">&#129417;</span>
    <div><div class="header-title">Biblioteca URB</div><div class="header-sub">SENA ADSO</div></div>
  </a>
  <nav class="header-nav">
    <a href="<%= request.getContextPath() %>/dashboard" class="nav-item">&#128200; Mi panel</a>
    <a href="<%= request.getContextPath() %>/libro"     class="nav-item">&#128218; Libros</a>
    <a href="<%= request.getContextPath() %>/prestamo"  class="nav-item">&#128203; Pr&eacute;stamos</a>
    <a href="<%= request.getContextPath() %>/perfil"    class="nav-item active">&#128100; Mi Perfil</a>
  </nav>
  <div class="header-user">
    <div class="tema-switcher">
      <button class="tema-btn active" data-tema="noche"     title="Noche">&#127769;</button>
      <button class="tema-btn"        data-tema="atardecer" title="Atardecer">&#127773;</button>
      <button class="tema-btn"        data-tema="amanecer"  title="Amanecer">&#127774;</button>
    </div>
    <span class="user-chip">&#129417; <%= nombre %></span>
    <span class="tipo-badge tipo-<%= tipo %>"><%= tipo %></span>
    <a href="<%= request.getContextPath() %>/logout" class="btn-logout">Salir</a>
  </div>
</header>

<!-- ═══ MODAL ÉXITO ═══ -->
<% if (exito != null) { %>
<div class="urb-modal-overlay" id="mExito">
  <div class="urb-modal-exito">
    <div class="urb-icon e">&#10003;</div>
    <h2 class="urb-t e">&#161;Listo!</h2>
    <p class="urb-msg"><%= exito %></p>
    <button class="urb-btn e" onclick="document.getElementById('mExito').remove()">Entendido</button>
  </div>
</div>
<script>setTimeout(()=>{const m=document.getElementById('mExito');if(m)m.remove();},4000);</script>
<% } %>

<!-- ═══ MODAL ERROR ═══ -->
<% if (error != null) { %>
<div class="urb-modal-overlay" id="mError">
  <div class="urb-modal-error">
    <div class="urb-icon err">&#9888;</div>
    <h2 class="urb-t err">&#161;Error!</h2>
    <p class="urb-msg"><%= error %></p>
    <button class="urb-btn err" onclick="document.getElementById('mError').remove()">Entendido</button>
  </div>
</div>
<% } %>

<!-- ═══ ACTION BAR ═══ -->
<div class="action-bar compact">
  <a href="<%= request.getContextPath() %>/dashboard" class="btn-back">&#8592; Volver al panel</a>
  <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">&#128100; Mi Perfil</h2>
</div>

<!-- ═══ TARJETA ═══ -->
<div class="perfil-container">
  <div class="perfil-card">

    <!-- Avatar + nombre -->
    <div class="perfil-header">
      <div class="perfil-avatar">
        <%= usuario.getNombres().substring(0,1).toUpperCase() %><%= usuario.getApellidos().substring(0,1).toUpperCase() %>
      </div>
      <div class="perfil-nombre"><%= usuario.getNombreCompleto() %></div>
      <span class="perfil-tipo <%= usuario.getTipoUsuario() %>"><%= usuario.getTipoUsuario() %></span>
    </div>

    <!-- Tabs -->
    <div class="perfil-tabs">
      <button class="tab-btn <%= !"password".equals(seccionActiva) ? "active" : "" %>"
              onclick="cambiarTab('info')" id="tabBtnInfo">
        &#128100; Informaci&oacute;n personal
      </button>
      <button class="tab-btn <%= "password".equals(seccionActiva) ? "active" : "" %>"
              onclick="cambiarTab('password')" id="tabBtnPw">
        &#128274; Cambiar contrase&ntilde;a
      </button>
    </div>

    <div class="perfil-body">

      <!-- ══════════════════════════════════════════
           PANEL: INFORMACIÓN PERSONAL
      ══════════════════════════════════════════ -->
      <div class="tab-panel <%= !"password".equals(seccionActiva) ? "active" : "" %>" id="panelInfo">

        <!-- Vista: datos actuales -->
        <div id="vistaInfo">
          <div class="form-section">&#128100; Datos actuales</div>
          <div class="perfil-info">
            <div class="info-item">
              <div class="info-label">Documento</div>
              <div class="info-value"><%= usuario.getDocumento() %></div>
            </div>
            <div class="info-item">
              <div class="info-label">Nombres</div>
              <div class="info-value"><%= usuario.getNombres() %></div>
            </div>
            <div class="info-item">
              <div class="info-label">Apellidos</div>
              <div class="info-value"><%= usuario.getApellidos() %></div>
            </div>
            <div class="info-item">
              <div class="info-label">Correo electr&oacute;nico</div>
              <div class="info-value"><%= usuario.getEmail() != null && !usuario.getEmail().isEmpty() ? usuario.getEmail() : "No registrado" %></div>
            </div>
            <div class="info-item">
              <div class="info-label">Tel&eacute;fono</div>
              <div class="info-value"><%= usuario.getTelefono() != null && !usuario.getTelefono().isEmpty() ? usuario.getTelefono() : "No registrado" %></div>
            </div>
            <div class="info-item">
              <div class="info-label">Estado</div>
              <div class="info-value" style="color:<%= "ACTIVO".equals(usuario.getEstado()) ? "#6ee7b7" : "#fca5a5" %>">
                <%= usuario.getEstado() %>
              </div>
            </div>
          </div>
          <div class="perfil-acciones">
            <button type="button" class="btn-primary" onclick="abrirEdicion()">
              &#9998; Editar informaci&oacute;n
            </button>
          </div>
        </div>

        <!-- Formulario edición -->
        <div id="formInfoWrap" style="display:none">
          <div class="form-section">&#9998; Editar datos personales</div>
          <form action="<%= request.getContextPath() %>/perfil?accion=info" method="post"
                class="needs-validation" novalidate>

            <div class="form-grid">
              <!-- Documento: solo lectura -->
              <div class="form-item-readonly">
                <div class="info-label">Documento</div>
                <div class="info-value"><%= usuario.getDocumento() %></div>
                <div class="campo-bloqueado">&#128274; No modificable</div>
              </div>

              <div class="form-item">
                <label class="form-label">Nombres <span class="req">*</span></label>
                <input type="text" name="nombres"
                       value="<%= usuario.getNombres() %>"
                       class="form-control" required maxlength="100"
                       placeholder="Nombres">
              </div>

              <div class="form-item">
                <label class="form-label">Apellidos <span class="req">*</span></label>
                <input type="text" name="apellidos"
                       value="<%= usuario.getApellidos() %>"
                       class="form-control" required maxlength="100"
                       placeholder="Apellidos">
              </div>

              <div class="form-item">
                <label class="form-label">Correo electr&oacute;nico</label>
                <input type="email" name="email"
                       value="<%= usuario.getEmail() != null ? usuario.getEmail() : "" %>"
                       class="form-control" maxlength="150"
                       placeholder="correo@uniboyaca.edu.co">
              </div>

              <div class="form-item">
                <label class="form-label">Tel&eacute;fono</label>
                <input type="tel" name="telefono"
                       value="<%= usuario.getTelefono() != null ? usuario.getTelefono() : "" %>"
                       class="form-control" maxlength="20"
                       placeholder="3001234567">
              </div>
            </div>

            <div class="perfil-acciones">
              <button type="button" class="btn-secondary" onclick="cerrarEdicion()">&#10005; Cancelar</button>
              <button type="submit" class="btn-primary">&#128190; Guardar cambios</button>
            </div>
          </form>
        </div>

      </div><!-- /panelInfo -->

      <!-- ══════════════════════════════════════════
           PANEL: CAMBIAR CONTRASEÑA
      ══════════════════════════════════════════ -->
      <div class="tab-panel <%= "password".equals(seccionActiva) ? "active" : "" %>" id="panelPw">

        <div class="form-section">&#128274; Cambiar contrase&ntilde;a</div>

        <form action="<%= request.getContextPath() %>/perfil" method="post"
              class="needs-validation" novalidate>

          <div style="display:grid;gap:1rem;margin-bottom:1.5rem">

            <div class="form-item">
              <label class="form-label">Contrase&ntilde;a actual <span class="req">*</span></label>
              <div class="input-pw-wrap">
                <input type="password" id="pwActual" name="passwordActual"
                       class="form-control" placeholder="Tu contrase&ntilde;a actual"
                       required autocomplete="current-password">
                <span class="pw-toggle" onclick="togglePw('pwActual',this)">&#128065;</span>
              </div>
            </div>

            <div class="form-item">
              <label class="form-label">Nueva contrase&ntilde;a <span class="req">*</span></label>
              <div class="input-pw-wrap">
                <input type="password" id="pwNueva" name="passwordNueva"
                       class="form-control" placeholder="M&iacute;nimo 6 caracteres"
                       required minlength="6" autocomplete="new-password">
                <span class="pw-toggle" onclick="togglePw('pwNueva',this)">&#128065;</span>
              </div>
            </div>

            <div class="form-item">
              <label class="form-label">Confirmar nueva contrase&ntilde;a <span class="req">*</span></label>
              <div class="input-pw-wrap">
                <input type="password" id="pwConfirm" name="passwordConfirm"
                       class="form-control" placeholder="Repite la nueva contrase&ntilde;a"
                       required minlength="6" autocomplete="new-password">
                <span class="pw-toggle" onclick="togglePw('pwConfirm',this)">&#128065;</span>
              </div>
              <div id="matchMsg" class="match-msg"></div>
            </div>

          </div>

          <div class="perfil-acciones">
            <button type="submit" class="btn-primary">&#128190; Guardar contrase&ntilde;a</button>
          </div>
        </form>
      </div><!-- /panelPw -->

    </div><!-- /perfil-body -->
  </div><!-- /perfil-card -->
</div><!-- /perfil-container -->

<footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
/* ─── TABS ────────────────────────────────────────────────────── */
function cambiarTab(tab) {
  document.getElementById('panelInfo').classList.toggle('active', tab === 'info');
  document.getElementById('panelPw').classList.toggle('active',   tab === 'password');
  document.getElementById('tabBtnInfo').classList.toggle('active', tab === 'info');
  document.getElementById('tabBtnPw').classList.toggle('active',   tab === 'password');
}

/* ─── EDICIÓN INFO ────────────────────────────────────────────── */
function abrirEdicion() {
  document.getElementById('vistaInfo').style.display   = 'none';
  document.getElementById('formInfoWrap').style.display = 'block';
}
function cerrarEdicion() {
  document.getElementById('formInfoWrap').style.display = 'none';
  document.getElementById('vistaInfo').style.display   = 'block';
}

/* Si hubo error/éxito en info, abrir el formulario automáticamente */
<% if ("info".equals(seccionActiva) && error != null) { %>
abrirEdicion();
<% } %>

/* ─── MOSTRAR/OCULTAR CONTRASEÑA ──────────────────────────────── */
function togglePw(id, icon) {
  var inp = document.getElementById(id);
  if (inp.type === 'password') { inp.type = 'text';     icon.textContent = '\uD83D\uDE48'; }
  else                         { inp.type = 'password'; icon.textContent = '\uD83D\uDC41'; }
}

/* ─── COINCIDENCIA CONTRASEÑAS ────────────────────────────────── */
var pwNueva   = document.getElementById('pwNueva');
var pwConfirm = document.getElementById('pwConfirm');
var matchMsg  = document.getElementById('matchMsg');

function checkMatch() {
  if (!pwConfirm.value.length) { matchMsg.style.display = 'none'; return; }
  matchMsg.style.display = 'block';
  if (pwNueva.value === pwConfirm.value) {
    matchMsg.textContent = '\u2714 Las contrase\u00F1as coinciden';
    matchMsg.style.color = '#86efac';
    pwConfirm.setCustomValidity('');
  } else {
    matchMsg.textContent = '\u2716 Las contrase\u00F1as no coinciden';
    matchMsg.style.color = '#fca5a5';
    pwConfirm.setCustomValidity('no coincide');
  }
}
pwNueva.addEventListener('input', checkMatch);
pwConfirm.addEventListener('input', checkMatch);

/* ─── BOOTSTRAP VALIDATION ────────────────────────────────────── */
document.querySelectorAll('.needs-validation').forEach(function(f) {
  f.addEventListener('submit', function(e) {
    checkMatch();
    if (!f.checkValidity()) { e.preventDefault(); e.stopPropagation(); }
    f.classList.add('was-validated');
  });
});

/* ─── TEMA SWITCHER ───────────────────────────────────────────── */
document.querySelectorAll('.tema-btn').forEach(function(btn) {
  btn.addEventListener('click', function() {
    document.querySelectorAll('.tema-btn').forEach(function(b){ b.classList.remove('active'); });
    this.classList.add('active');
    var tema = this.dataset.tema;
    document.body.className = '';
    if (tema === 'atardecer') document.body.classList.add('modo-atardecer');
    else if (tema === 'amanecer') document.body.classList.add('modo-amanecer');
    localStorage.setItem('tema-biblioteca', tema);
  });
});
var temaGuardado = localStorage.getItem('tema-biblioteca');
if (temaGuardado) {
  document.querySelectorAll('.tema-btn').forEach(function(b){ b.classList.remove('active'); });
  var btnT = document.querySelector('[data-tema="' + temaGuardado + '"]');
  if (btnT) btnT.classList.add('active');
  if (temaGuardado === 'atardecer') document.body.classList.add('modo-atardecer');
  else if (temaGuardado === 'amanecer') document.body.classList.add('modo-amanecer');
}
</script>

<style>
.gatito-f{position:fixed;bottom:90px;left:12px;z-index:50;font-size:2.2rem;cursor:pointer;
  animation:gf 3s ease-in-out infinite;filter:drop-shadow(0 2px 8px rgba(167,139,250,.4))}
@keyframes gf{0%,100%{transform:translateY(0) rotate(-5deg)}50%{transform:translateY(-8px) rotate(5deg)}}
.gatito-f:hover{transform:scale(1.3)}
</style>
<div class="gatito-f" title="Biblicat" onclick="this.textContent=['🐱','😸','😺','🐈','😻'][Math.floor(Math.random()*5)]">\uD83D\uDC31</div>
<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
</body>
</html>