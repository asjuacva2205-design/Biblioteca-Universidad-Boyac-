<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String exito = (String) request.getAttribute("exito");
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Registrarse · Biblioteca URB</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%;font-family:'Segoe UI',system-ui,sans-serif}
body{min-height:100vh;display:flex;align-items:center;justify-content:center;padding:1.5rem;
  background:linear-gradient(135deg,#0a0a1a 0%,#1e0a4e 50%,#0a1a3e 100%);
  background-size:300% 300%;animation:bg 10s ease infinite;overflow-x:hidden}
@keyframes bg{0%{background-position:0% 50%}50%{background-position:100% 50%}100%{background-position:0% 50%}}
.star{position:fixed;border-radius:50%;background:#fff;animation:twk ease-in-out infinite;pointer-events:none}
@keyframes twk{0%,100%{opacity:.1}50%{opacity:.7}}
.card{position:relative;z-index:1;background:rgba(20,10,50,.9);backdrop-filter:blur(24px);
  border:1px solid rgba(167,139,250,.2);border-radius:28px;width:100%;max-width:500px;overflow:hidden;
  box-shadow:0 32px 80px rgba(0,0,0,.6);animation:cin .7s cubic-bezier(.34,1.4,.64,1) both}
@keyframes cin{from{opacity:0;transform:translateY(40px) scale(.93)}to{opacity:1;transform:translateY(0) scale(1)}}
.card-top{background:linear-gradient(135deg,#4c1d95,#7c3aed 50%,#a855f7);padding:1.6rem 2rem 1.4rem;
  text-align:center;position:relative}
.card-top::before{content:'';position:absolute;top:0;left:0;right:0;height:4px;
  background:linear-gradient(90deg,#a78bfa,#f59e0b,#34d399,#a78bfa);background-size:200% 100%;
  animation:shimmer 3s linear infinite}
@keyframes shimmer{0%{background-position:200% 0}100%{background-position:-200% 0}}
.card-top::after{content:'';position:absolute;bottom:-1px;left:0;right:0;height:20px;
  background:rgba(20,10,50,.9);border-radius:20px 20px 0 0}
.card-icon{font-size:2rem;margin-bottom:.5rem;animation:bob 3s ease-in-out infinite;display:block}
@keyframes bob{0%,100%{transform:translateY(0)}50%{transform:translateY(-6px)}}
.card-title{color:#fff;font-size:1.2rem;font-weight:800}
.card-sub{color:rgba(255,255,255,.6);font-size:.78rem;margin-top:.2rem}
.card-body{padding:1.6rem 2rem 1.8rem}
.alerta-err{background:rgba(239,68,68,.15);border:1px solid rgba(239,68,68,.4);border-left:4px solid #ef4444;
  border-radius:10px;padding:.7rem 1rem;margin-bottom:1rem;font-size:.84rem;color:#fca5a5;display:flex;align-items:center;gap:.5rem}
.alerta-ok{background:rgba(52,211,153,.12);border:1px solid rgba(52,211,153,.3);border-left:4px solid #34d399;
  border-radius:10px;padding:.7rem 1rem;margin-bottom:1rem;font-size:.84rem;color:#6ee7b7;display:flex;align-items:center;gap:.5rem}
.grupo{margin-bottom:.9rem}
.grupo label{display:block;font-size:.78rem;font-weight:700;color:#c4b5fd;margin-bottom:.35rem}
.grupo input,.grupo select{width:100%;padding:.7rem 1rem;border:1.5px solid rgba(167,139,250,.25);
  border-radius:10px;font-size:.9rem;font-family:inherit;color:#e0d7ff;
  background:rgba(255,255,255,.05);outline:none;transition:all .22s}
.grupo input:focus,.grupo select:focus{border-color:#a78bfa;background:rgba(167,139,250,.08);
  box-shadow:0 0 0 3px rgba(167,139,250,.12)}
.grupo input::placeholder{color:rgba(255,255,255,.25)}
.grupo select option{background:#1e0a4e;color:#e0d7ff}
.row2{display:grid;grid-template-columns:1fr 1fr;gap:.8rem}
/* tipo selector visual */
.tipo-grid{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;margin-bottom:.9rem}
.tipo-card{padding:.9rem;border:1.5px solid rgba(167,139,250,.2);border-radius:12px;cursor:pointer;
  text-align:center;transition:all .2s;background:rgba(255,255,255,.04)}
.tipo-card:hover{border-color:rgba(167,139,250,.5);background:rgba(167,139,250,.08)}
.tipo-card input{display:none}
.tipo-card.selected{border-color:#a78bfa;background:rgba(124,58,237,.2)}
.tipo-emoji{font-size:1.8rem;display:block;margin-bottom:.4rem}
.tipo-nombre{font-weight:700;font-size:.88rem;color:#c4b5fd}
.tipo-desc{font-size:.72rem;color:rgba(255,255,255,.45);margin-top:.2rem}
.btn-reg{width:100%;padding:.85rem;background:linear-gradient(135deg,#7c3aed,#a855f7);
  color:#fff;border:none;border-radius:12px;font-size:1rem;font-weight:700;cursor:pointer;
  transition:all .3s;box-shadow:0 6px 20px rgba(124,58,237,.4);letter-spacing:.3px;margin-top:.4rem}
.btn-reg:hover{transform:translateY(-3px);box-shadow:0 10px 30px rgba(124,58,237,.55)}
.pie{text-align:center;margin-top:1rem;font-size:.8rem;color:rgba(255,255,255,.4)}
.pie a{color:#a78bfa;text-decoration:none;font-weight:600}
.pie a:hover{color:#c4b5fd}
</style>
</head>
<body>
<script>for(let i=0;i<50;i++){const s=document.createElement('div');s.className='star';const z=Math.random()*2+.5;s.style.cssText='width:'+z+'px;height:'+z+'px;top:'+Math.random()*100+'%;left:'+Math.random()*100+'%;animation-duration:'+(2+Math.random()*4)+'s;animation-delay:'+Math.random()*4+'s';document.body.appendChild(s);}</script>

<div style="width:100%;max-width:500px;position:relative;z-index:1">
<div class="card">
  <div class="card-top">
    <span class="card-icon">&#129417;</span>
    <div class="card-title">Crear cuenta</div>
    <div class="card-sub">Biblioteca Universidad Regional de Boyac&aacute;</div>
  </div>
  <div class="card-body">
    <% if (error!=null && !error.isEmpty()) { %><div class="alerta-err"><span>&#9888;</span> <%= error %></div><% } %>
    <% if (exito!=null && !exito.isEmpty()) { %><div class="alerta-ok"><span>&#10003;</span> <%= exito %></div><% } %>

    <form action="<%= request.getContextPath() %>/registro" method="post">
      <!-- Selector de tipo -->
      <div style="font-size:.78rem;font-weight:700;color:#c4b5fd;margin-bottom:.5rem">&#127919; Tipo de cuenta <span style="color:#f87171">*</span></div>
      <div class="tipo-grid">
        <label class="tipo-card" id="card-est" onclick="selTipo('ESTUDIANTE')">
          <input type="radio" name="tipoUsuario" value="ESTUDIANTE" required>
          <span class="tipo-emoji">&#127979;</span>
          <div class="tipo-nombre">Estudiante</div>
          <div class="tipo-desc">Solicita pr&eacute;stamos y ve tus multas</div>
        </label>
        <label class="tipo-card" id="card-doc" onclick="selTipo('DOCENTE')">
          <input type="radio" name="tipoUsuario" value="DOCENTE">
          <span class="tipo-emoji">&#128218;</span>
          <div class="tipo-nombre">Docente</div>
          <div class="tipo-desc">Solicita pr&eacute;stamos y visualiza el cat&aacute;logo</div>
        </label>
      </div>

      <div class="grupo">
        <label>N&uacute;mero de documento <span style="color:#f87171">*</span></label>
        <input type="text" name="documento" placeholder="C&eacute;dula / documento" required maxlength="20">
      </div>
      <div class="row2">
        <div class="grupo">
          <label>Nombres <span style="color:#f87171">*</span></label>
          <input type="text" name="nombres" placeholder="Nombres" required maxlength="100">
        </div>
        <div class="grupo">
          <label>Apellidos <span style="color:#f87171">*</span></label>
          <input type="text" name="apellidos" placeholder="Apellidos" required maxlength="100">
        </div>
      </div>
      <div class="grupo">
        <label>Correo electr&oacute;nico</label>
        <input type="email" name="email" placeholder="correo@uniboyaca.edu.co" maxlength="150">
      </div>
      <div class="grupo">
        <label>Tel&eacute;fono</label>
        <input type="text" name="telefono" placeholder="3001234567" maxlength="20">
      </div>
      <div class="row2">
        <div class="grupo">
          <label>Contrase&ntilde;a <span style="color:#f87171">*</span></label>
          <input type="password" name="password" placeholder="M&iacute;nimo 6 caracteres" required minlength="6">
        </div>
        <div class="grupo">
          <label>Repetir contrase&ntilde;a <span style="color:#f87171">*</span></label>
          <input type="password" name="password2" placeholder="Confirmar" required>
        </div>
      </div>
      <button type="submit" class="btn-reg">&#10003; &nbsp;Crear mi cuenta</button>
    </form>

    <div class="pie" style="margin-top:1.1rem">
      &#191;Ya tienes cuenta? <a href="<%= request.getContextPath() %>/login">Inicia sesi&oacute;n</a>
    </div>
  </div>
</div>
</div>

<script>
function selTipo(t){
  document.getElementById('card-est').classList.toggle('selected',t==='ESTUDIANTE');
  document.getElementById('card-doc').classList.toggle('selected',t==='DOCENTE');
}
</script>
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
</body>
</html>
