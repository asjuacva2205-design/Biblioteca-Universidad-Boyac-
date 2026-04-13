<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String error    = (String) request.getAttribute("error");
    String docIng   = (String) request.getAttribute("docIngresado");
    // Mensaje de éxito desde registro
    String exitoSes = (String) session.getAttribute("exito");
    if (exitoSes != null) session.removeAttribute("exito");
    if (docIng == null) docIng = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Ingresar · Biblioteca URB</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%;font-family:'Segoe UI',system-ui,sans-serif}
body{
  min-height:100vh;display:flex;align-items:center;justify-content:center;
  padding:1.5rem;overflow:hidden;
  background:linear-gradient(135deg,#0a0a1a 0%,#1e0a4e 50%,#0a1a3e 100%);
  background-size:300% 300%;animation:bg-move 10s ease infinite;
}
@keyframes bg-move{0%{background-position:0% 50%}50%{background-position:100% 50%}100%{background-position:0% 50%}}

/* estrellas */
.star{position:fixed;border-radius:50%;background:#fff;animation:twk ease-in-out infinite;pointer-events:none}
@keyframes twk{0%,100%{opacity:.1}50%{opacity:.8}}

/* tarjeta */
.card{
  position:relative;z-index:1;
  background:rgba(20,10,50,.85);
  backdrop-filter:blur(24px);
  border:1px solid rgba(167,139,250,.2);
  border-radius:28px;
  width:100%;max-width:420px;
  overflow:hidden;
  box-shadow:0 32px 80px rgba(0,0,0,.6),0 0 0 1px rgba(167,139,250,.1);
  animation:cin .7s cubic-bezier(.34,1.4,.64,1) both;
}
@keyframes cin{from{opacity:0;transform:translateY(40px) scale(.93)}to{opacity:1;transform:translateY(0) scale(1)}}

/* banda arcoiris top */
.card-top{
  background:linear-gradient(135deg,#4c1d95,#7c3aed 50%,#a855f7);
  padding:2rem 2rem 1.8rem;text-align:center;position:relative;
}
.card-top::after{
  content:'';position:absolute;bottom:-1px;left:0;right:0;height:24px;
  background:rgba(20,10,50,.85);border-radius:24px 24px 0 0;
}
/* barra shimmer */
.card-top::before{
  content:'';position:absolute;top:0;left:0;right:0;height:4px;
  background:linear-gradient(90deg,#a78bfa,#f59e0b,#34d399,#a78bfa);
  background-size:200% 100%;animation:shimmer 3s linear infinite;
}
@keyframes shimmer{0%{background-position:200% 0}100%{background-position:-200% 0}}

.buho-mini{
  width:72px;height:72px;margin:0 auto 1rem;
  background:rgba(255,255,255,.12);border:2px solid rgba(255,255,255,.25);
  border-radius:50%;display:flex;align-items:center;justify-content:center;
  font-size:2.2rem;
  animation:float-owl 4s ease-in-out infinite;
}
@keyframes float-owl{0%,100%{transform:translateY(0) rotate(-3deg)}50%{transform:translateY(-8px) rotate(3deg)}}
.card-titulo{font-size:1.3rem;font-weight:800;color:#fff}
.card-sub{font-size:.78rem;color:rgba(255,255,255,.65);margin-top:.25rem}

/* body */
.card-body{padding:1.8rem 2rem 2rem}

/* alerta */
.alerta{
  background:rgba(239,68,68,.15);border:1px solid rgba(239,68,68,.4);border-left:4px solid #ef4444;
  border-radius:10px;padding:.7rem 1rem;margin-bottom:1.2rem;
  font-size:.85rem;color:#fca5a5;display:flex;align-items:center;gap:.5rem;
  animation:shake .4s ease;
}
@keyframes shake{0%,100%{transform:translateX(0)}25%{transform:translateX(-6px)}75%{transform:translateX(6px)}}

/* inputs */
.grupo{margin-bottom:1.1rem}
.grupo label{display:block;font-size:.8rem;font-weight:700;color:#c4b5fd;margin-bottom:.4rem}
.grupo input{
  width:100%;padding:.78rem 1rem;
  border:1.5px solid rgba(167,139,250,.25);border-radius:10px;
  font-size:.93rem;font-family:inherit;
  color:#e0d7ff;background:rgba(255,255,255,.05);outline:none;
  transition:all .22s;
}
.grupo input:focus{
  border-color:#a78bfa;background:rgba(167,139,250,.08);
  box-shadow:0 0 0 4px rgba(167,139,250,.12);transform:translateY(-1px);
}
.grupo input::placeholder{color:rgba(255,255,255,.25)}

/* boton */
.btn-login{
  width:100%;padding:.88rem;
  background:linear-gradient(135deg,#7c3aed,#a855f7);
  background-size:200% 100%;
  color:#fff;border:none;border-radius:12px;
  font-size:1rem;font-weight:700;cursor:pointer;margin-top:.4rem;
  transition:all .3s;box-shadow:0 6px 20px rgba(124,58,237,.4);
  letter-spacing:.3px;
}
.btn-login:hover{background-position:right center;transform:translateY(-3px);box-shadow:0 10px 30px rgba(124,58,237,.55)}
.btn-login:active{transform:translateY(-1px)}

/* separador */
.sep{display:flex;align-items:center;gap:.6rem;margin:1.4rem 0 1rem;font-size:.72rem;color:rgba(255,255,255,.3)}
.sep::before,.sep::after{content:'';flex:1;height:1px;background:rgba(255,255,255,.1)}

/* creds */
.creds-box{background:rgba(167,139,250,.06);border:1px dashed rgba(167,139,250,.25);border-radius:12px;padding:.85rem 1rem}
.creds-titulo{font-size:.7rem;font-weight:800;color:#a78bfa;text-transform:uppercase;letter-spacing:.8px;margin-bottom:.55rem}
.cred-fila{display:flex;align-items:center;gap:.45rem;padding:.3rem .4rem;border-radius:8px;cursor:pointer;transition:background .15s;margin-bottom:.2rem}
.cred-fila:last-child{margin-bottom:0}
.cred-fila:hover{background:rgba(167,139,250,.12)}
.cred-badge{font-size:.66rem;font-weight:700;padding:.12rem .5rem;border-radius:20px;white-space:nowrap;background:#4c1d95;color:#c4b5fd;border:1px solid rgba(167,139,250,.3)}
.cred-badge.doc{background:#1e3a5f;color:#93c5fd;border-color:rgba(59,130,246,.3)}
.cred-badge.prof{background:#14532d;color:#86efac;border-color:rgba(34,197,94,.3)}
.cred-texto{font-size:.76rem;color:rgba(255,255,255,.55);font-family:monospace}
.cred-rol{font-size:.7rem;color:rgba(255,255,255,.35);margin-left:auto}

/* sello */
.sello{text-align:center;margin-top:1rem;font-size:.7rem;color:rgba(255,255,255,.25);position:relative;z-index:1}
</style>
</head>
<body>

<script>
for(let i=0;i<60;i++){
  const s=document.createElement('div');
  s.className='star';
  const sz=Math.random()*2.5+.5;
  s.style.cssText='width:'+sz+'px;height:'+sz+'px;top:'+Math.random()*100+'%;left:'+Math.random()*100+'%;animation-duration:'+(2+Math.random()*4)+'s;animation-delay:'+Math.random()*4+'s';
  document.body.appendChild(s);
}
</script>

<div style="width:100%;max-width:420px;position:relative;z-index:1">
<div class="card">
  <div class="card-top">
    <div class="buho-mini">&#129417;</div>
    <div class="card-titulo">Biblioteca URB</div>
    <a href="<%= request.getContextPath() %>/inicio.jsp" style="display:inline-block;margin-top:.5rem;font-size:.75rem;color:rgba(255,255,255,.5);text-decoration:none">← Volver al inicio</a>
    <div class="card-sub">Universidad Regional de Boyac&aacute; &middot; SENA ADSO 2026</div>
  </div>
  <div class="card-body">
    <% String exito2=(String)request.getAttribute("exito"); %>
    <% if (exitoSes!=null && !exitoSes.isEmpty()) { %>
    <div class="alerta" style="background:rgba(52,211,153,.12);border-color:rgba(52,211,153,.4);color:#6ee7b7"><span>&#10003;</span> <%=exitoSes%></div>
    <% } %>
    <% if (exito2!=null && !exito2.isEmpty()) { %>
    <div class="alerta" style="background:rgba(52,211,153,.12);border-color:rgba(52,211,153,.4);color:#6ee7b7"><span>&#10003;</span> <%=exito2%></div>
    <% } %>
    <% if (error != null && !error.isEmpty()) { %>
    <div class="alerta"><span>&#9888;</span> <%= error %></div>
    <% } %>

    <form action="<%= request.getContextPath() %>/login" method="post">
      <div class="grupo">
        <label for="documento">&#128100; Documento</label>
        <input type="text" id="documento" name="documento" value="<%= docIng %>" placeholder="N&uacute;mero de documento" required autocomplete="username">
      </div>
      <div class="grupo">
        <label for="password">&#128274; Contrase&ntilde;a</label>
        <input type="password" id="password" name="password" placeholder="&bull;&bull;&bull;&bull;&bull;&bull;&bull;&bull;" required autocomplete="current-password">
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:.7rem;margin-top:.4rem">
      <button type="submit" class="btn-login" style="margin-top:0">&#129417; &nbsp;Ingresar</button>
      <a href="<%= request.getContextPath() %>/registro" style="background:rgba(167,139,250,.15);color:#a78bfa;border:1.5px solid rgba(167,139,250,.4);padding:.88rem 1rem;border-radius:12px;font-size:.88rem;font-weight:700;text-decoration:none;display:flex;align-items:center;white-space:nowrap;transition:all .2s" onmouseover="this.style.background='rgba(167,139,250,.25)'" onmouseout="this.style.background='rgba(167,139,250,.15)'">&#128221; Registrarse</a>
    </div>
    </form>

    <div class="sep">credenciales disponibles</div>
    <div class="creds-box">
      <div class="creds-titulo">&#128273; Usuarios de prueba</div>
      <div class="cred-fila" onclick="fill('1004567890','admin123')" title="Clic para autocompletar">
        <span class="cred-badge">1004567890</span>
        <span class="cred-texto">admin123</span>
        <span class="cred-rol">ADMIN &#128737;</span>
      </div>
      <div class="cred-fila" onclick="fill('1001234567','biblo123')" title="Clic para autocompletar">
        <span class="cred-badge doc">1001234567</span>
        <span class="cred-texto">biblo123</span>
        <span class="cred-rol">Estudiante</span>
      </div>
      <div class="cred-fila" onclick="fill('1005678901','biblo123')" title="Clic para autocompletar">
        <span class="cred-badge prof">1005678901</span>
        <span class="cred-texto">biblo123</span>
        <span class="cred-rol">Docente</span>
      </div>
    </div>
  </div>
</div>
<div class="sello">SENA &middot; Centro CIMM Boyac&aacute; &middot; 2026</div>
</div>

<script>
function fill(d,p){
  document.getElementById('documento').value=d;
  document.getElementById('password').value=p;
}
document.getElementById('documento').focus();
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
</body>
</html>
