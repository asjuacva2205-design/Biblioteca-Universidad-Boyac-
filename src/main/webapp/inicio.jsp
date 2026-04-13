<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="co.biblioteca.uniboyaca.model.Libro, co.biblioteca.uniboyaca.dao.LibroDAO, java.util.*" %>
<%
    String usuarioSesion = (String) session.getAttribute("nombreUsuario");
    boolean logueado = (usuarioSesion != null && !usuarioSesion.isEmpty());

    // Cargar libros para las cards
    List<Libro> librosDestacados = new ArrayList<>();
    try {
        LibroDAO libroDAO = new LibroDAO();
        librosDestacados = libroDAO.listarTodos();
    } catch(Exception e) { /* si la BD no está lista, lista vacía */ }
    
    // Paginación del catálogo
    int librosPorPagina = 10;
    int totalLibros = librosDestacados.size();
    int totalPaginas = (int) Math.ceil((double) totalLibros / librosPorPagina);
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Biblioteca · Universidad Regional de Boyac&aacute;</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<style>
*{box-sizing:border-box;margin:0;padding:0}
html{scroll-behavior:smooth}
html,body{height:100%;font-family:'Segoe UI',system-ui,sans-serif;overflow-x:hidden}
body{background:linear-gradient(180deg,#0a0a1a 0%,#0d1b3e 40%,#1a0a3e 70%,#2d0a3e 100%);min-height:100vh;position:relative}

/* ── MODO ATARDECER ── */
body.modo-atardecer{background:linear-gradient(180deg,#1a0f2e 0%,#2d1b4e 30%,#5c3d6e 60%,#e8a87c 90%,#f4c896 100%)}
body.modo-atardecer .navbar{background:rgba(45,27,78,.9)}
body.modo-atardecer .feature-card{background:rgba(45,27,78,.8);border-color:rgba(232,168,124,.2)}
body.modo-atardecer .carousel-card{background:rgba(45,27,78,.9)}
body.modo-atardecer .libro-card{background:rgba(45,27,78,.9)}
body.modo-atardecer .contacto-card{background:rgba(45,27,78,.8)}

/* ── MODO AMANECER ── */
body.modo-amanecer{background:linear-gradient(180deg,#0f1628 0%,#1e2a4a 20%,#3d4a6e 40%,#7b8fb0 60%,#c4a87a 80%,#f5d89a 100%)}
body.modo-amanecer .navbar{background:rgba(30,42,74,.9)}
body.modo-amanecer .feature-card{background:rgba(30,42,74,.8);border-color:rgba(196,168,122,.2)}

/* ── ESTRELLAS ── */
.stars{position:fixed;inset:0;pointer-events:none;z-index:0;overflow:hidden}
.star{position:absolute;border-radius:50%;background:#fff;animation:twinkle ease-in-out infinite}
@keyframes twinkle{0%,100%{opacity:.15;transform:scale(1)}50%{opacity:.9;transform:scale(1.5)}}

/* ── LLUVIA (modo claro) ── */
.rain-container{position:fixed;inset:0;pointer-events:none;z-index:0;overflow:hidden;display:none}
body.modo-atardecer .rain-container,
body.modo-amanecer .rain-container{display:block}
body.modo-atardecer .stars,
body.modo-amanecer .stars{display:none}
.raindrop{position:absolute;width:2px;height:12px;background:linear-gradient(180deg,transparent,rgba(255,255,255,.25),rgba(255,255,255,.4));
  border-radius:2px;animation:rain-fall linear infinite}
@keyframes rain-fall{0%{transform:translateY(-20px);opacity:0}10%{opacity:1}90%{opacity:1}100%{transform:translateY(100vh);opacity:0}}

/* ── LUNA ── */
.luna{position:fixed;top:40px;right:80px;width:90px;height:90px;border-radius:50%;
  background:radial-gradient(circle at 35% 35%,#fff9d0,#f4c842);
  box-shadow:0 0 40px rgba(244,200,66,.5),0 0 80px rgba(244,200,66,.2);z-index:1;
  animation:luna-float 6s ease-in-out infinite}
@keyframes luna-float{0%,100%{transform:translateY(0)}50%{transform:translateY(-12px)}}
.luna::after{content:'';position:absolute;top:10px;left:15px;width:20px;height:20px;
  border-radius:50%;background:rgba(200,160,0,.3)}

/* ── GATITO ── */
.gatito-wrapper{position:fixed;bottom:80px;left:-120px;z-index:50;animation:gatito-entra 1.2s cubic-bezier(.34,1.4,.64,1) 2s forwards}
@keyframes gatito-entra{to{left:0}}
.gatito{font-size:3rem;cursor:pointer;filter:drop-shadow(0 4px 12px rgba(167,139,250,.5));
  animation:gatito-float 3s ease-in-out infinite;transition:transform .2s}
.gatito:hover{transform:scale(1.2) rotate(-10deg)}
.gatito-burbuja{position:absolute;bottom:110%;left:50%;transform:translateX(-50%);
  background:rgba(30,10,80,.95);border:1px solid rgba(167,139,250,.4);border-radius:14px;
  padding:.5rem .9rem;font-size:.78rem;color:#c4b5fd;white-space:nowrap;
  opacity:0;transition:opacity .3s;pointer-events:none}
.gatito-wrapper:hover .gatito-burbuja{opacity:1}
@keyframes gatito-float{0%,100%{transform:translateY(0)}50%{transform:translateY(-8px)}}

/* ── NAVBAR ── */
.navbar{position:fixed;top:0;left:0;right:0;z-index:100;padding:.9rem 2.5rem;
  display:flex;align-items:center;justify-content:space-between;
  background:rgba(10,10,26,.6);backdrop-filter:blur(16px);
  border-bottom:1px solid rgba(255,255,255,.08);animation:slideDown .7s ease both}
@keyframes slideDown{from{transform:translateY(-100%);opacity:0}to{transform:translateY(0);opacity:1}}
.nav-brand{display:flex;align-items:center;gap:.6rem;color:#fff;font-weight:800;font-size:1.1rem;text-decoration:none}
.nav-owl-icon{font-size:1.6rem;animation:bob 2s ease-in-out infinite}
@keyframes bob{0%,100%{transform:translateY(0)}50%{transform:translateY(-4px)}}
.nav-links{display:flex;gap:1rem;align-items:center}
.nav-link{color:rgba(255,255,255,.75);text-decoration:none;font-size:.88rem;font-weight:500;transition:all .25s ease}
.nav-link:hover{color:#a78bfa;transform:translateY(-1px)}
.btn-nav{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.45rem 1.2rem;
  border-radius:20px;font-size:.85rem;font-weight:700;text-decoration:none;transition:all .25s;
  box-shadow:0 4px 15px rgba(124,58,237,.3)}
.btn-nav:hover{transform:translateY(-2px);box-shadow:0 6px 20px rgba(124,58,237,.5)}
.btn-nav-outline{background:transparent;color:#a78bfa;padding:.45rem 1.2rem;border-radius:20px;
  font-size:.85rem;font-weight:700;text-decoration:none;transition:all .25s;
  border:1.5px solid rgba(167,139,250,.5)}
.btn-nav-outline:hover{background:rgba(167,139,250,.1);transform:translateY(-2px)}
.btn-nav-danger{background:linear-gradient(135deg,#ef4444,#f87171);color:#fff;padding:.45rem 1.2rem;
  border-radius:20px;font-size:.85rem;font-weight:700;text-decoration:none;transition:all .25s}
.btn-nav-danger:hover{transform:translateY(-2px);opacity:.9}

/* Tema switcher */
.tema-switcher{display:flex;align-items:center;gap:.3rem;background:rgba(255,255,255,.08);
  border:1px solid rgba(255,255,255,.15);border-radius:25px;padding:.2rem}
.tema-btn{background:transparent;border:none;padding:.35rem .65rem;border-radius:20px;
  font-size:.72rem;cursor:pointer;color:rgba(255,255,255,.5);transition:all .2s}
.tema-btn:hover{color:rgba(255,255,255,.8)}
.tema-btn.active{background:rgba(167,139,250,.3);color:#e0d7ff}

/* ── HERO ── */
.hero{min-height:100vh;display:flex;flex-direction:column;align-items:center;justify-content:center;
  text-align:center;padding:6rem 2rem 3rem;position:relative;z-index:2}

/* ── BÚHO ── */
.buho-wrapper{position:relative;margin-bottom:2rem;animation:owl-float 4s ease-in-out infinite}
@keyframes owl-float{0%,100%{transform:translateY(0)}50%{transform:translateY(-18px)}}
.buho{width:180px;height:180px;position:relative}
.buho-body{width:120px;height:140px;background:linear-gradient(180deg,#4c1d95 0%,#5b21b6 40%,#6d28d9 100%);
  border-radius:60px 60px 50px 50px;position:absolute;bottom:0;left:50%;transform:translateX(-50%);
  box-shadow:0 8px 30px rgba(109,40,217,.4)}
.buho-panza{width:70px;height:80px;background:linear-gradient(180deg,#e0d7ff,#c4b5fd);
  border-radius:40px;position:absolute;bottom:10px;left:50%;transform:translateX(-50%)}
.buho-panza::after{content:'';position:absolute;width:50px;height:55px;
  background:repeating-linear-gradient(0deg,transparent,transparent 6px,rgba(124,58,237,.15) 6px,rgba(124,58,237,.15) 7px);
  border-radius:30px;top:10px;left:50%;transform:translateX(-50%)}
.buho-cabeza{width:100px;height:95px;background:linear-gradient(180deg,#4c1d95,#5b21b6);
  border-radius:50%;position:absolute;top:0;left:50%;transform:translateX(-50%);
  box-shadow:0 4px 20px rgba(76,29,149,.5)}
.buho-oreja{width:22px;height:28px;background:#4c1d95;position:absolute;top:-14px;
  clip-path:polygon(50% 0%,0% 100%,100% 100%)}
.buho-oreja.izq{left:12px}.buho-oreja.der{right:12px}
.buho-oreja::after{content:'';position:absolute;width:10px;height:14px;background:#a78bfa;
  top:4px;left:50%;transform:translateX(-50%);clip-path:polygon(50% 0%,0% 100%,100% 100%)}
.buho-ojos{position:absolute;top:28px;left:50%;transform:translateX(-50%);display:flex;gap:14px}
.buho-ojo{width:26px;height:26px;background:#fff;border-radius:50%;display:flex;align-items:center;
  justify-content:center;position:relative;animation:parpadeo 4s ease-in-out infinite}
@keyframes parpadeo{0%,92%,100%{transform:scaleY(1)}94%,98%{transform:scaleY(.1)}}
.buho-pupila{width:14px;height:14px;background:#1e1b4b;border-radius:50%;position:relative}
.buho-pupila::after{content:'';position:absolute;width:5px;height:5px;background:#fff;
  border-radius:50%;top:2px;left:2px}
.buho-ojo::before{content:'';position:absolute;width:32px;height:32px;border-radius:50%;
  border:2px solid #a78bfa;opacity:.6}
.buho-pico{width:20px;height:14px;background:linear-gradient(180deg,#f59e0b,#d97706);
  position:absolute;top:55px;left:50%;transform:translateX(-50%);
  clip-path:polygon(50% 100%,0% 0%,100% 0%);border-radius:2px}
.buho-ala{width:38px;height:80px;background:linear-gradient(180deg,#4c1d95,#3b0764);
  position:absolute;bottom:16px;border-radius:40px 10px 30px 10px}
.buho-ala.izq{left:-14px;animation:ala-flutter 3s ease-in-out infinite;animation-delay:.15s}
.buho-ala.der{right:-14px;animation:ala-flutter-der 3s ease-in-out infinite}
@keyframes ala-flutter{0%,100%{transform:rotate(-5deg)}50%{transform:rotate(5deg)}}
@keyframes ala-flutter-der{0%,100%{transform:scaleX(-1) rotate(-5deg)}50%{transform:scaleX(-1) rotate(5deg)}}
.buho-patas{position:absolute;bottom:-16px;left:50%;transform:translateX(-50%);display:flex;gap:16px}
.buho-pata{width:18px;height:20px;background:#f59e0b;
  clip-path:polygon(0 0,100% 0,80% 100%,60% 60%,40% 100%,20% 60%,0 100%)}
.buho-brillo{position:absolute;top:8px;left:20px;width:16px;height:8px;background:rgba(255,255,255,.25);
  border-radius:50%;transform:rotate(-30deg)}

/* ── TÍTULO LETRAS BRINCANDO ── */
.titulo-hero{font-size:clamp(2rem,5vw,3.8rem);font-weight:900;letter-spacing:.05em;color:#fff;margin-bottom:.5rem;line-height:1.1}
.titulo-hero .letra{display:inline-block;animation:brincar 2.5s ease-in-out infinite;text-shadow:0 0 20px rgba(167,139,250,.6)}
.titulo-hero .letra:nth-child(1){animation-delay:.00s;color:#a78bfa}
.titulo-hero .letra:nth-child(2){animation-delay:.20s}
.titulo-hero .letra:nth-child(3){animation-delay:.40s}
.titulo-hero .letra:nth-child(4){animation-delay:.60s}
.titulo-hero .letra:nth-child(5){animation-delay:.80s}
.titulo-hero .letra:nth-child(6){animation-delay:1.00s}
.titulo-hero .letra:nth-child(7){animation-delay:1.20s}
.titulo-hero .letra:nth-child(8){animation-delay:1.40s}
.titulo-hero .letra:nth-child(9){animation-delay:1.60s}
.titulo-hero .letra:nth-child(10){animation-delay:1.80s;color:#f59e0b}
@keyframes brincar{0%,100%{transform:translateY(0) scale(1)}30%{transform:translateY(-14px) scale(1.08)}60%{transform:translateY(0) scale(.97)}80%{transform:translateY(-5px) scale(1.02)}}
.subtitulo-hero{font-size:1.1rem;color:rgba(255,255,255,.7);margin-bottom:2.5rem;letter-spacing:.03em;animation:fadeUp 1s ease .5s both}
@keyframes fadeUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
.hero-badges{display:flex;gap:.7rem;justify-content:center;flex-wrap:wrap;margin-bottom:2.5rem;animation:fadeUp 1s ease .7s both}
.badge{padding:.35rem 1rem;border-radius:20px;font-size:.78rem;font-weight:700;border:1px solid}
.badge-purple{background:rgba(124,58,237,.2);color:#c4b5fd;border-color:rgba(124,58,237,.4)}
.badge-amber{background:rgba(245,158,11,.15);color:#fcd34d;border-color:rgba(245,158,11,.35)}
.badge-blue{background:rgba(59,130,246,.15);color:#93c5fd;border-color:rgba(59,130,246,.35)}
.hero-btns{display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;animation:fadeUp 1s ease .9s both}
.btn-hero-primary{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.85rem 2.2rem;
  border-radius:30px;font-size:1rem;font-weight:700;text-decoration:none;
  box-shadow:0 8px 30px rgba(124,58,237,.4);transition:all .3s;border:none;cursor:pointer}
.btn-hero-primary:hover{transform:translateY(-4px);box-shadow:0 12px 40px rgba(124,58,237,.6)}
.btn-hero-secondary{background:rgba(255,255,255,.1);color:#fff;padding:.85rem 2.2rem;border-radius:30px;
  font-size:1rem;font-weight:600;text-decoration:none;border:1.5px solid rgba(255,255,255,.3);
  backdrop-filter:blur(8px);transition:all .3s}
.btn-hero-secondary:hover{background:rgba(255,255,255,.2);transform:translateY(-3px)}
.btn-hero-danger{background:linear-gradient(135deg,#ef4444,#dc2626);color:#fff;padding:.85rem 2.2rem;
  border-radius:30px;font-size:1rem;font-weight:700;text-decoration:none;
  box-shadow:0 8px 30px rgba(239,68,68,.3);transition:all .3s}
.btn-hero-danger:hover{transform:translateY(-4px);box-shadow:0 12px 40px rgba(239,68,68,.5)}

/* ── FEATURES CARDS ── */
.features{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:1.2rem;
  max-width:900px;width:100%;margin:3rem auto 0;padding:0 1rem;animation:fadeUp 1s ease 1.1s both;position:relative;z-index:2}
.feature-card{background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.12);border-radius:16px;
  padding:1.4rem;text-align:center;backdrop-filter:blur(8px);transition:all .35s cubic-bezier(.34,1,.64,1);text-decoration:none;display:block}
.feature-card:hover{background:rgba(255,255,255,.1);transform:translateY(-6px);border-color:rgba(167,139,250,.4);
  box-shadow:0 12px 30px rgba(124,58,237,.2)}
.feature-icon{font-size:2rem;margin-bottom:.6rem;display:block}
.feature-title{color:#e0d7ff;font-weight:700;font-size:.95rem;margin-bottom:.3rem}
.feature-desc{color:rgba(255,255,255,.5);font-size:.78rem;line-height:1.5}

/* ── CARRUSEL DINÁMICO ── */
.carousel-section{position:relative;z-index:2;padding:3rem 0;overflow:hidden;background:rgba(0,0,0,.15)}
.carousel-titulo{text-align:center;margin-bottom:2rem}
.carousel-titulo h2{font-size:1.8rem;font-weight:800;color:#e0d7ff;margin-bottom:.5rem}
.carousel-titulo p{color:rgba(255,255,255,.5);font-size:.9rem}
.linea-deco{width:80px;height:3px;background:linear-gradient(90deg,#7c3aed,#a855f7);border-radius:3px;margin:.8rem auto 0}

.carousel-wrapper{position:relative;max-width:100%;overflow:hidden;padding:1rem 0}
.carousel-track{display:flex;gap:1.5rem;animation:scroll-infinite 60s linear infinite;width:max-content}
.carousel-track:hover{animation-play-state:paused}

@keyframes scroll-infinite{
  0%{transform:translateX(0)}
  100%{transform:translateX(-50%)}
}

.carousel-card{flex:0 0 280px;background:rgba(20,10,60,.9);border:1px solid rgba(167,139,250,.2);
  border-radius:20px;overflow:hidden;cursor:pointer;transition:all .4s cubic-bezier(.34,1.2,.64,1);
  position:relative}
.carousel-card:hover{transform:scale(1.05) translateY(-8px);border-color:rgba(167,139,250,.5);
  box-shadow:0 25px 60px rgba(124,58,237,.35)}
.carousel-portada{width:100%;height:200px;object-fit:cover;transition:transform .5s ease}
.carousel-card:hover .carousel-portada{transform:scale(1.08)}
.carousel-portada-fallback{width:100%;height:200px;background:linear-gradient(135deg,#4c1d95,#7c3aed);
  display:flex;align-items:center;justify-content:center;font-size:4rem}
.carousel-info{padding:1rem}
.carousel-titulo-libro{font-weight:700;font-size:.92rem;color:#e0d7ff;margin-bottom:.3rem;line-height:1.3;
  display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.carousel-autor{font-size:.78rem;color:rgba(167,139,250,.85);margin-bottom:.5rem}
.carousel-estado{display:flex;align-items:center;justify-content:space-between}
.chip-disp{background:rgba(52,211,153,.15);color:#34d399;border:1px solid rgba(52,211,153,.3);
  padding:.15rem .6rem;border-radius:20px;font-size:.7rem;font-weight:700}
.chip-pres{background:rgba(245,158,11,.15);color:#fcd34d;border:1px solid rgba(245,158,11,.3);
  padding:.15rem .6rem;border-radius:20px;font-size:.7rem;font-weight:700}

/* Controles del carrusel */
.carousel-controls{display:flex;justify-content:center;gap:1rem;margin-top:1.5rem}
.carousel-btn{background:rgba(124,58,237,.2);border:1.5px solid rgba(167,139,250,.3);color:#a78bfa;
  width:48px;height:48px;border-radius:50%;font-size:1.3rem;cursor:pointer;transition:all .3s;
  display:flex;align-items:center;justify-content:center}
.carousel-btn:hover{background:rgba(124,58,237,.4);transform:scale(1.1)}

/* ── SECCIÓN CATÁLOGO CARDS ── */
.seccion{position:relative;z-index:2;padding:4rem 1.5rem}
.seccion-titulo{text-align:center;margin-bottom:2.5rem}
.seccion-titulo h2{font-size:2rem;font-weight:800;color:#e0d7ff;margin-bottom:.5rem}
.seccion-titulo p{color:rgba(255,255,255,.55);font-size:.95rem}

/* FILTROS */
.filtros-bar{max-width:1200px;margin:0 auto 1.5rem;display:flex;gap:.8rem;flex-wrap:wrap;align-items:center;padding:0 .5rem}
.filtro-input{flex:1;min-width:200px;padding:.6rem 1rem .6rem 2.2rem;border:1.5px solid rgba(167,139,250,.25);
  border-radius:12px;background:rgba(255,255,255,.05);color:#e0d7ff;font-size:.9rem;outline:none;transition:all .25s;
  background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23a78bfa' stroke-width='2'%3E%3Ccircle cx='11' cy='11' r='8'/%3E%3Cline x1='21' y1='21' x2='16.65' y2='16.65'/%3E%3C/svg%3E");
  background-repeat:no-repeat;background-position:.7rem center;background-size:1rem}
.filtro-input:focus{border-color:#a78bfa;box-shadow:0 0 0 3px rgba(167,139,250,.12)}
.filtro-input::placeholder{color:rgba(255,255,255,.3)}
.filtro-select{padding:.6rem 1rem;border:1.5px solid rgba(167,139,250,.25);border-radius:12px;
  background:rgba(30,10,80,.8);color:#e0d7ff;font-size:.9rem;outline:none;cursor:pointer;transition:all .25s}
.filtro-select:focus{border-color:#a78bfa}
.filtro-select option{background:#1e0a50}

/* CARDS LIBROS */
.libros-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:1.4rem;max-width:1200px;margin:0 auto}
.libro-card{background:rgba(20,10,60,.8);border:1px solid rgba(167,139,250,.18);border-radius:18px;
  overflow:hidden;transition:all .4s cubic-bezier(.34,1.2,.64,1);cursor:pointer;position:relative;
  animation:cardFadeIn .5s ease both}
@keyframes cardFadeIn{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
.libro-card:hover{transform:translateY(-10px) scale(1.02);border-color:rgba(167,139,250,.5);
  box-shadow:0 20px 50px rgba(124,58,237,.3)}
.libro-portada{width:100%;height:220px;object-fit:cover;transition:transform .5s ease}
.libro-card:hover .libro-portada{transform:scale(1.05)}
.libro-portada-fallback{width:100%;height:220px;background:linear-gradient(135deg,#4c1d95,#7c3aed);
  display:flex;align-items:center;justify-content:center;font-size:4rem}
.libro-info{padding:1rem}
.libro-titulo{font-weight:700;font-size:.9rem;color:#e0d7ff;margin-bottom:.3rem;line-height:1.3;
  display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.libro-autor{font-size:.75rem;color:rgba(167,139,250,.8);margin-bottom:.4rem}
.libro-categoria{font-size:.7rem;background:rgba(124,58,237,.2);color:#c4b5fd;
  padding:.15rem .55rem;border-radius:20px;display:inline-block;margin-bottom:.5rem}
.libro-estado{display:flex;align-items:center;justify-content:space-between}
.libro-anio{font-size:.7rem;color:rgba(255,255,255,.35)}
.libro-overlay{position:absolute;inset:0;background:rgba(10,5,30,.9);display:flex;flex-direction:column;
  align-items:center;justify-content:center;padding:1.2rem;opacity:0;transition:opacity .3s;text-align:center}
.libro-card:hover .libro-overlay{opacity:1}
.overlay-titulo{color:#e0d7ff;font-weight:700;font-size:.95rem;margin-bottom:.5rem}
.overlay-desc{color:rgba(255,255,255,.7);font-size:.78rem;line-height:1.5;
  display:-webkit-box;-webkit-line-clamp:4;-webkit-box-orient:vertical;overflow:hidden;margin-bottom:1rem}
.overlay-btn{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.5rem 1.2rem;
  border-radius:20px;font-size:.8rem;font-weight:700;text-decoration:none;transition:all .2s;border:none;cursor:pointer}
.overlay-btn:hover{transform:scale(1.05)}

/* ── PAGINACIÓN ── */
.paginacion{display:flex;justify-content:center;align-items:center;gap:.5rem;margin-top:2rem;flex-wrap:wrap}
.paginacion-btn{background:rgba(124,58,237,.2);border:1.5px solid rgba(167,139,250,.3);color:#a78bfa;
  padding:.5rem 1rem;border-radius:12px;font-size:.85rem;font-weight:600;cursor:pointer;transition:all .25s;
  text-decoration:none;display:inline-flex;align-items:center;gap:.3rem}
.paginacion-btn:hover{background:rgba(124,58,237,.4);transform:translateY(-2px)}
.paginacion-btn.active{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;border-color:transparent}
.paginacion-btn.disabled{opacity:.4;cursor:not-allowed;pointer-events:none}
.paginacion-info{color:rgba(255,255,255,.5);font-size:.85rem;margin:0 1rem}

/* ── MODAL DETALLE ── */
.modal-overlay{position:fixed;inset:0;background:rgba(5,2,20,.85);backdrop-filter:blur(10px);
  z-index:500;display:none;align-items:center;justify-content:center;padding:1.5rem}
.modal-overlay.active{display:flex;animation:modalIn .4s cubic-bezier(.34,1.2,.64,1)}
@keyframes modalIn{from{opacity:0;transform:scale(.9)}to{opacity:1;transform:scale(1)}}
.modal-box{background:linear-gradient(135deg,rgba(30,10,80,.97),rgba(15,5,45,.97));
  border:1px solid rgba(167,139,250,.3);border-radius:24px;max-width:680px;width:100%;
  max-height:90vh;overflow-y:auto;position:relative;box-shadow:0 40px 100px rgba(0,0,0,.7)}
.modal-box::-webkit-scrollbar{width:6px}
.modal-box::-webkit-scrollbar-track{background:transparent}
.modal-box::-webkit-scrollbar-thumb{background:rgba(167,139,250,.3);border-radius:3px}
.modal-cerrar{position:absolute;top:1rem;right:1rem;background:rgba(255,255,255,.1);border:none;
  color:#fff;width:36px;height:36px;border-radius:50%;cursor:pointer;font-size:1.1rem;
  transition:all .2s;z-index:10}
.modal-cerrar:hover{background:rgba(239,68,68,.3);transform:rotate(90deg)}
.modal-contenido{display:flex;gap:1.5rem;padding:2rem}
.modal-portada{width:180px;min-width:180px;height:240px;object-fit:cover;border-radius:12px;
  box-shadow:0 8px 30px rgba(0,0,0,.5)}
.modal-portada-fallback{width:180px;min-width:180px;height:240px;background:linear-gradient(135deg,#4c1d95,#7c3aed);
  border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:5rem}
.modal-datos{flex:1}
.modal-titulo{font-size:1.3rem;font-weight:800;color:#e0d7ff;margin-bottom:.4rem;line-height:1.3}
.modal-autor{color:#a78bfa;font-size:.9rem;margin-bottom:.8rem}
.modal-chips{display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1rem}
.modal-chip{padding:.2rem .7rem;border-radius:20px;font-size:.72rem;font-weight:700}
.mc-cat{background:rgba(124,58,237,.2);color:#c4b5fd;border:1px solid rgba(124,58,237,.3)}
.mc-ed{background:rgba(59,130,246,.15);color:#93c5fd;border:1px solid rgba(59,130,246,.25)}
.mc-anio{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.25)}
.modal-desc{color:rgba(255,255,255,.7);font-size:.88rem;line-height:1.7;margin-bottom:1rem}
.modal-meta{display:grid;grid-template-columns:1fr 1fr;gap:.5rem;margin-bottom:1.2rem}
.modal-meta-item{background:rgba(255,255,255,.04);border-radius:10px;padding:.5rem .8rem}
.modal-meta-label{font-size:.68rem;color:rgba(255,255,255,.4);text-transform:uppercase;letter-spacing:.5px}
.modal-meta-val{font-size:.85rem;color:#e0d7ff;font-weight:600}
.modal-estado-disp{background:rgba(52,211,153,.12);color:#34d399;border:1px solid rgba(52,211,153,.25);
  padding:.4rem 1rem;border-radius:20px;font-size:.82rem;font-weight:700;display:inline-block;margin-bottom:1rem}
.modal-estado-pres{background:rgba(245,158,11,.12);color:#fcd34d;border:1px solid rgba(245,158,11,.25);
  padding:.4rem 1rem;border-radius:20px;font-size:.82rem;font-weight:700;display:inline-block;margin-bottom:1rem}
.modal-btn-prest{background:linear-gradient(135deg,#7c3aed,#a855f7);color:#fff;padding:.65rem 1.5rem;
  border-radius:20px;font-size:.88rem;font-weight:700;text-decoration:none;transition:all .3s;display:inline-block}
.modal-btn-prest:hover{transform:translateY(-2px);box-shadow:0 8px 20px rgba(124,58,237,.4)}

/* ── ESTADÍSTICAS ── */
.stats-section{position:relative;z-index:2;padding:3rem 1.5rem;background:rgba(255,255,255,.02)}
.stats-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:1.2rem;max-width:900px;margin:0 auto}
.stat-item{text-align:center;animation:fadeUp .6s ease both}
.stat-num{font-size:2.5rem;font-weight:900;background:linear-gradient(135deg,#a78bfa,#f59e0b);
  -webkit-background-clip:text;-webkit-text-fill-color:transparent;display:block;line-height:1}
.stat-label{font-size:.82rem;color:rgba(255,255,255,.5);margin-top:.3rem}
.stat-icon2{font-size:1.5rem;margin-bottom:.3rem;display:block}

/* ── CONTACTO ── */
.contacto-section{position:relative;z-index:2;padding:4rem 1.5rem;border-top:1px solid rgba(255,255,255,.06)}
.contacto-card{max-width:700px;margin:0 auto;background:rgba(255,255,255,.04);border:1px solid rgba(167,139,250,.15);
  border-radius:24px;padding:2.5rem;text-align:center}
.contacto-card h2{font-size:1.6rem;font-weight:800;color:#e0d7ff;margin-bottom:.5rem}
.contacto-card p{color:rgba(255,255,255,.55);margin-bottom:2rem;font-size:.95rem}
.contacto-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:1rem;margin-bottom:2rem}
.contacto-item{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.08);border-radius:14px;
  padding:1.2rem;transition:all .3s}
.contacto-item:hover{border-color:rgba(167,139,250,.3);transform:translateY(-4px)}
.contacto-icon{font-size:1.8rem;margin-bottom:.5rem;display:block}
.contacto-label{font-size:.75rem;color:rgba(255,255,255,.4);text-transform:uppercase;letter-spacing:.5px}
.contacto-val{font-size:.85rem;color:#c4b5fd;font-weight:600;margin-top:.2rem}
.form-contacto{text-align:left}
.form-contacto input,.form-contacto textarea{width:100%;padding:.75rem 1rem;background:rgba(255,255,255,.05);
  border:1.5px solid rgba(167,139,250,.2);border-radius:12px;color:#e0d7ff;font-size:.9rem;
  font-family:inherit;outline:none;margin-bottom:.8rem;transition:border-color .25s}
.form-contacto input:focus,.form-contacto textarea:focus{border-color:#a78bfa}
.form-contacto input::placeholder,.form-contacto textarea::placeholder{color:rgba(255,255,255,.25)}
.form-contacto textarea{resize:vertical;min-height:100px}
.form-contacto button{width:100%;padding:.85rem;background:linear-gradient(135deg,#7c3aed,#a855f7);
  color:#fff;border:none;border-radius:12px;font-size:1rem;font-weight:700;cursor:pointer;transition:all .3s}
.form-contacto button:hover{transform:translateY(-2px);box-shadow:0 8px 20px rgba(124,58,237,.4)}

/* ── FOOTER ── */
.footer{text-align:center;padding:2rem;color:rgba(255,255,255,.35);font-size:.78rem;position:relative;z-index:2;
  border-top:1px solid rgba(255,255,255,.06)}
.footer strong{color:rgba(167,139,250,.8)}

/* ── SCROLL SUAVE ── */
.scroll-top{position:fixed;bottom:2rem;right:2rem;background:linear-gradient(135deg,#7c3aed,#a855f7);
  color:#fff;border:none;width:50px;height:50px;border-radius:50%;cursor:pointer;font-size:1.3rem;
  z-index:200;opacity:0;transition:all .3s;box-shadow:0 4px 20px rgba(124,58,237,.5);font-weight:700}
.scroll-top.visible{opacity:1}
.scroll-top:hover{transform:translateY(-3px) scale(1.1)}

/* ── SIN RESULTADOS ── */
.sin-resultados{text-align:center;padding:4rem 2rem;color:rgba(255,255,255,.4)}
.sin-resultados .emoji{font-size:4rem;display:block;margin-bottom:1rem}

/* Responsive */
@media(max-width:768px){
  .modal-contenido{flex-direction:column;align-items:center}
  .modal-portada,.modal-portada-fallback{width:140px;min-width:140px;height:190px}
  .carousel-card{flex:0 0 240px}
}
</style>
</head>
<body>

<div class="stars" id="stars"></div>
<div class="rain-container" id="rainContainer"></div>
<div class="luna"></div>

<!-- Gatito animado -->
<div class="gatito-wrapper" id="gatitoW">
  <div class="gatito" id="gatito">&#128049;</div>
  <div class="gatito-burbuja">&#161;Hola! Soy Biblicat &#128218;</div>
</div>

<!-- Scroll top -->
<button class="scroll-top" id="scrollTop" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</button>

<!-- NAVBAR -->
<nav class="navbar">
  <a href="<%= request.getContextPath() %>/inicio.jsp" class="nav-brand">
    <span class="nav-owl-icon">&#129417;</span>
    <span>BibliotecaURB</span>
  </a>
  <div class="nav-links">
    <a href="#carrusel" class="nav-link">Destacados</a>
    <a href="#catalogo" class="nav-link">Cat&aacute;logo</a>
    <a href="#estadisticas" class="nav-link">Estad&iacute;sticas</a>
    <a href="#contacto" class="nav-link">Contacto</a>
    <!-- Tema switcher -->
    <div class="tema-switcher">
      <button class="tema-btn active" onclick="setTema('oscuro')" title="Noche">&#127769;</button>
      <button class="tema-btn" onclick="setTema('atardecer')" title="Atardecer">&#127773;</button>
      <button class="tema-btn" onclick="setTema('amanecer')" title="Amanecer">&#127774;</button>
    </div>
    <% if (logueado) { %>
    <a href="<%= request.getContextPath() %>/dashboard" class="btn-nav-outline">&#128202; Mi Panel</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-nav-danger">&#128682; Cerrar sesi&oacute;n</a>
    <% } else { %>
    <a href="<%= request.getContextPath() %>/registro" class="btn-nav-outline">&#128221; Registrarse</a>
    <a href="<%= request.getContextPath() %>/login" class="btn-nav">&#128274; Ingresar</a>
    <% } %>
  </div>
</nav>

<!-- HERO -->
<section class="hero">
  <div class="buho-wrapper">
    <div class="buho">
      <div class="buho-ala izq"></div>
      <div class="buho-ala der"></div>
      <div class="buho-body"><div class="buho-panza"></div></div>
      <div class="buho-cabeza">
        <div class="buho-brillo"></div>
        <div class="buho-oreja izq"></div>
        <div class="buho-oreja der"></div>
        <div class="buho-ojos">
          <div class="buho-ojo"><div class="buho-pupila"></div></div>
          <div class="buho-ojo"><div class="buho-pupila"></div></div>
        </div>
        <div class="buho-pico"></div>
      </div>
      <div class="buho-patas"><div class="buho-pata"></div><div class="buho-pata"></div></div>
    </div>
  </div>

  <h1 class="titulo-hero">
    <span class="letra">B</span><span class="letra">I</span><span class="letra">B</span><span class="letra">L</span><span class="letra">I</span><span class="letra">O</span><span class="letra">T</span><span class="letra">E</span><span class="letra">C</span><span class="letra">A</span>
  </h1>
  <h2 style="font-size:clamp(1rem,2.5vw,1.6rem);color:#c4b5fd;font-weight:600;margin-bottom:.6rem;animation:fadeUp 1s ease .3s both;letter-spacing:.08em">
    Universidad Regional de Boyac&aacute;
  </h2>
  <p class="subtitulo-hero">
    Sistema de Gesti&oacute;n de Biblioteca &middot; SENA ADSO 2026<br>
    <span style="font-size:.85rem;color:rgba(255,255,255,.45)">Libros &middot; Pr&eacute;stamos &middot; Multas &middot; Usuarios</span>
  </p>

  <div class="hero-badges">
    <span class="badge badge-purple">&#128218; Cat&aacute;logo digital</span>
    <span class="badge badge-amber">&#9201;&#65039; Pr&eacute;stamos en l&iacute;nea</span>
    <span class="badge badge-blue">&#128203; Control de multas</span>
  </div>

  <div class="hero-btns">
    <% if (logueado) { %>
    <a href="<%= request.getContextPath() %>/dashboard" class="btn-hero-primary">&#128202; &nbsp;Mi Panel</a>
    <a href="<%= request.getContextPath() %>/logout" class="btn-hero-danger">&#128682; &nbsp;Cerrar sesi&oacute;n</a>
    <% } else { %>
    <a href="<%= request.getContextPath() %>/login" class="btn-hero-primary">&#128274; &nbsp;Ingresar</a>
    <a href="<%= request.getContextPath() %>/registro" class="btn-hero-secondary" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.4)">
      &#128221; &nbsp;Registrarse
    </a>
    <% } %>
    <a href="#carrusel" class="btn-hero-secondary">Explorar &#8595;</a>
  </div>
</section>

<!-- FEATURES -->
<section id="features" style="position:relative;z-index:2;padding:0 1rem 2rem">
  <div class="features">
    <a href="#catalogo" class="feature-card" style="text-decoration:none">
      <span class="feature-icon">&#128218;</span>
      <div class="feature-title">Cat&aacute;logo Completo</div>
      <div class="feature-desc">Explora todos los libros con portadas, res&uacute;menes y estado de disponibilidad.</div>
    </a>
    <a href="<%= request.getContextPath() %>/login" class="feature-card" style="text-decoration:none">
      <span class="feature-icon">&#128203;</span>
      <div class="feature-title">Pr&eacute;stamos</div>
      <div class="feature-desc">Solicita pr&eacute;stamos y haz seguimiento de tus libros con fechas autom&aacute;ticas.</div>
    </a>
    <a href="<%= request.getContextPath() %>/login" class="feature-card" style="text-decoration:none">
      <span class="feature-icon">&#128176;</span>
      <div class="feature-title">Multas</div>
      <div class="feature-desc">Consulta y gestiona multas generadas autom&aacute;ticamente por retrasos.</div>
    </a>
    <a href="<%= request.getContextPath() %>/login" class="feature-card" style="text-decoration:none">
      <span class="feature-icon">&#128101;</span>
      <div class="feature-title">Usuarios</div>
      <div class="feature-desc">Estudiantes, docentes y administradores con roles diferenciados.</div>
    </a>
  </div>
</section>

<!-- CARRUSEL DINÁMICO -->
<section id="carrusel" class="carousel-section">
  <div class="carousel-titulo">
    <h2>&#11088; Libros Destacados</h2>
    <p>Nuestra colecci&oacute;n en movimiento. Haz clic en cualquier libro para ver m&aacute;s detalles.</p>
    <div class="linea-deco"></div>
  </div>
  
  <div class="carousel-wrapper">
    <div class="carousel-track" id="carouselTrack">
      <% 
      // Duplicamos los libros para crear el efecto infinito
      for (int rep = 0; rep < 2; rep++) {
        for (int i = 0; i < librosDestacados.size(); i++) {
          Libro lb = librosDestacados.get(i);
          String portada = (lb.getPortadaUrl() != null && !lb.getPortadaUrl().isEmpty()) ? lb.getPortadaUrl() : "";
          String desc = (lb.getDescripcion() != null && !lb.getDescripcion().isEmpty()) ? lb.getDescripcion() : "Sin descripción disponible.";
          String autores = (lb.getAutores() != null) ? lb.getAutores() : "Autor desconocido";
          String catNombre = (lb.getNombreCategoria() != null) ? lb.getNombreCategoria() : "";
          String edNombre = (lb.getNombreEditorial() != null) ? lb.getNombreEditorial() : "";
      %>
      <div class="carousel-card"
           onclick="abrirModal(
             '<%= lb.getTitulo().replace("'","\\'").replace("\"","&quot;") %>',
             '<%= autores.replace("'","\\'").replace("\"","&quot;") %>',
             '<%= catNombre.replace("'","\\'") %>',
             '<%= edNombre.replace("'","\\'") %>',
             <%= lb.getAnioPublicacion() %>,
             <%= lb.getNumeroPaginas() %>,
             '<%= lb.getIsbn() != null ? lb.getIsbn() : "" %>',
             '<%= lb.isDisponible() ? "disponible" : "prestado" %>',
             '<%= desc.replace("'","\\'").replace("\"","&quot;").replace("\n"," ").replace("\r","") %>',
             '<%= portada %>',
             <%= lb.getIdLibro() %>
           )">
        <% if (!portada.isEmpty()) { %>
        <img class="carousel-portada" src="<%= portada %>" alt="<%= lb.getTitulo() %>"
             onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
        <div class="carousel-portada-fallback" style="display:none">&#128218;</div>
        <% } else { %>
        <div class="carousel-portada-fallback">&#128218;</div>
        <% } %>
        <div class="carousel-info">
          <div class="carousel-titulo-libro"><%= lb.getTitulo() %></div>
          <div class="carousel-autor">&#9997;&#65039; <%= autores %></div>
          <div class="carousel-estado">
            <span class="<%= lb.isDisponible() ? "chip-disp" : "chip-pres" %>">
              <%= lb.isDisponible() ? "&#10003; Disponible" : "&#128228; Prestado" %>
            </span>
          </div>
        </div>
      </div>
      <% }} %>
    </div>
  </div>
  
  <div class="carousel-controls">
    <button class="carousel-btn" onclick="pausarCarrusel()" title="Pausar/Reanudar">&#9208;&#65039;</button>
  </div>
</section>

<!-- ESTADÍSTICAS -->
<section id="estadisticas" class="stats-section">
  <div class="seccion-titulo">
    <h2 style="color:#e0d7ff;font-size:1.8rem;font-weight:800">&#128202; En n&uacute;meros</h2>
    <div class="linea-deco"></div>
  </div>
  <div class="stats-grid">
    <div class="stat-item" style="animation-delay:.0s">
      <span class="stat-icon2">&#128218;</span>
      <span class="stat-num" id="cnt-libros"><%= librosDestacados.size() %></span>
      <div class="stat-label">Libros en cat&aacute;logo</div>
    </div>
    <div class="stat-item" style="animation-delay:.1s">
      <span class="stat-icon2">&#10003;</span>
      <span class="stat-num" id="cnt-disp">
        <%
    int contador = 0;
    for(Libro l : librosDestacados) {
        if(l.isDisponible()) {
            contador++;
        }
    }
%>
<%= contador %>
      </span>
      <div class="stat-label">Disponibles ahora</div>
    </div>
    <div class="stat-item" style="animation-delay:.2s">
      <span class="stat-icon2">&#127891;</span>
      <span class="stat-num">10</span>
      <div class="stat-label">Usuarios registrados</div>
    </div>
    <div class="stat-item" style="animation-delay:.3s">
      <span class="stat-icon2">&#128214;</span>
      <span class="stat-num">12</span>
      <div class="stat-label">Categor&iacute;as tem&aacute;ticas</div>
    </div>
  </div>
</section>

<!-- CATÁLOGO -->
<section id="catalogo" class="seccion">
  <div class="seccion-titulo">
    <h2>&#128218; Cat&aacute;logo de Libros</h2>
    <p>Explora nuestra colecci&oacute;n completa. Mostrando <%= Math.min(librosPorPagina, totalLibros) %> de <%= totalLibros %> libros.</p>
    <div class="linea-deco"></div>
  </div>

  <!-- FILTROS -->
  <div class="filtros-bar">
    <input type="text" class="filtro-input" id="busqueda" placeholder="Buscar por t&iacute;tulo, autor o ISBN..." oninput="filtrar()">
    <select class="filtro-select" id="filtroEstado" onchange="filtrar()">
      <option value="">Todos los estados</option>
      <option value="disponible">&#10003; Disponibles</option>
      <option value="prestado">&#128228; Prestados</option>
    </select>
    <select class="filtro-select" id="filtroCategoria" onchange="filtrar()">
      <option value="">Todas las categor&iacute;as</option>
      <%
        Set<String> cats = new LinkedHashSet<>();
        for (Libro lb : librosDestacados) {
          if (lb.getNombreCategoria() != null) cats.add(lb.getNombreCategoria());
        }
        for (String cat : cats) {
      %><option value="<%= cat %>"><%= cat %></option><%
        }
      %>
    </select>
  </div>

  <!-- GRID DE CARDS con paginación -->
  <div class="libros-grid" id="librosGrid">
    <% for (int i = 0; i < librosDestacados.size(); i++) {
        Libro lb = librosDestacados.get(i);
        String portada = (lb.getPortadaUrl() != null && !lb.getPortadaUrl().isEmpty()) ? lb.getPortadaUrl() : "";
        String desc = (lb.getDescripcion() != null && !lb.getDescripcion().isEmpty()) ? lb.getDescripcion() : "Sin descripción disponible.";
        String autores = (lb.getAutores() != null) ? lb.getAutores() : "Autor desconocido";
        String catNombre = (lb.getNombreCategoria() != null) ? lb.getNombreCategoria() : "";
        String edNombre = (lb.getNombreEditorial() != null) ? lb.getNombreEditorial() : "";
    %>
    <div class="libro-card"
         style="animation-delay:<%= (i % librosPorPagina) * 0.05 %>s;display:<%= i < librosPorPagina ? "block" : "none" %>"
         data-index="<%= i %>"
         data-titulo="<%= lb.getTitulo().toLowerCase() %>"
         data-autor="<%= autores.toLowerCase() %>"
         data-isbn="<%= lb.getIsbn() != null ? lb.getIsbn().toLowerCase() : "" %>"
         data-estado="<%= lb.isDisponible() ? "disponible" : "prestado" %>"
         data-categoria="<%= catNombre %>"
         onclick="abrirModal(
           '<%= lb.getTitulo().replace("'","\\'").replace("\"","&quot;") %>',
           '<%= autores.replace("'","\\'").replace("\"","&quot;") %>',
           '<%= catNombre.replace("'","\\'") %>',
           '<%= edNombre.replace("'","\\'") %>',
           <%= lb.getAnioPublicacion() %>,
           <%= lb.getNumeroPaginas() %>,
           '<%= lb.getIsbn() != null ? lb.getIsbn() : "" %>',
           '<%= lb.isDisponible() ? "disponible" : "prestado" %>',
           '<%= desc.replace("'","\\'").replace("\"","&quot;").replace("\n"," ").replace("\r","") %>',
           '<%= portada %>',
           <%= lb.getIdLibro() %>
         )">
      <% if (!portada.isEmpty()) { %>
      <img class="libro-portada" src="<%= portada %>" alt="<%= lb.getTitulo() %>"
           onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
      <div class="libro-portada-fallback" style="display:none">&#128218;</div>
      <% } else { %>
      <div class="libro-portada-fallback">&#128218;</div>
      <% } %>
      <div class="libro-overlay">
        <div class="overlay-titulo"><%= lb.getTitulo() %></div>
        <div class="overlay-desc"><%= desc %></div>
        <button class="overlay-btn">Ver detalle &#8594;</button>
      </div>
      <div class="libro-info">
        <div class="libro-titulo"><%= lb.getTitulo() %></div>
        <div class="libro-autor">&#9997;&#65039; <%= autores %></div>
        <div><span class="libro-categoria"><%= catNombre %></span></div>
        <div class="libro-estado">
          <span class="<%= lb.isDisponible() ? "chip-disp" : "chip-pres" %>">
            <%= lb.isDisponible() ? "&#10003; Disponible" : "&#128228; Prestado" %>
          </span>
          <span class="libro-anio"><%= lb.getAnioPublicacion() > 0 ? lb.getAnioPublicacion() : "" %></span>
        </div>
      </div>
    </div>
    <% } %>
  </div>

  <!-- PAGINACIÓN -->
  <div class="paginacion" id="paginacion">
    <button class="paginacion-btn" onclick="cambiarPagina(-1)" id="btnPrev">&#8592; Anterior</button>
    <span class="paginacion-info" id="paginaInfo">P&aacute;gina 1 de <%= totalPaginas %></span>
    <button class="paginacion-btn" onclick="cambiarPagina(1)" id="btnNext">Siguiente &#8594;</button>
    <button class="paginacion-btn" onclick="verTodos()" id="btnVerMas" style="margin-left:1rem">&#128218; Ver todos (<%= totalLibros %>)</button>
  </div>

  <div class="sin-resultados" id="sinResultados" style="display:none">
    <span class="emoji">&#128269;</span>
    <p>No se encontraron libros con esos filtros.</p>
  </div>
</section>

<!-- CONTACTO -->
<section id="contacto" class="contacto-section">
  <div class="seccion-titulo" style="margin-bottom:2rem">
    <h2 style="color:#e0d7ff;font-size:1.8rem;font-weight:800">&#128236; Cont&aacute;ctanos</h2>
    <p style="color:rgba(255,255,255,.55)">&#191;Tienes preguntas o sugerencias? Escr&iacute;benos.</p>
    <div class="linea-deco"></div>
  </div>
  <div class="contacto-card">
    <div class="contacto-grid">
      <div class="contacto-item">
        <span class="contacto-icon">&#128205;</span>
        <div class="contacto-label">Direcci&oacute;n</div>
        <div class="contacto-val">Tunja, Boyac&aacute;, Colombia</div>
      </div>
      <div class="contacto-item">
        <span class="contacto-icon">&#128222;</span>
        <div class="contacto-label">Tel&eacute;fono</div>
        <div class="contacto-val">(608) 740 1800</div>
      </div>
      <div class="contacto-item">
        <span class="contacto-icon">&#9993;&#65039;</span>
        <div class="contacto-label">Email</div>
        <div class="contacto-val">biblioteca@uniboyaca.edu.co</div>
      </div>
      <div class="contacto-item">
        <span class="contacto-icon">&#9200;</span>
        <div class="contacto-label">Horario</div>
        <div class="contacto-val">Lun-Vie: 7am - 6pm</div>
      </div>
    </div>
    <div class="form-contacto">
      <input type="text" placeholder="Tu nombre" id="cNombre">
      <input type="email" placeholder="Tu correo electr&oacute;nico" id="cEmail">
      <textarea placeholder="Tu mensaje..." id="cMensaje"></textarea>
      <button onclick="enviarContacto()">&#128232; Enviar mensaje</button>
    </div>
  </div>
</section>

<!-- MODAL DETALLE LIBRO -->
<div class="modal-overlay" id="modalOverlay" onclick="cerrarModal(event)">
  <div class="modal-box">
    <button class="modal-cerrar" onclick="cerrarModalBtn()">&#10005;</button>
    <div class="modal-contenido" id="modalContenido">
      <!-- Dinámico -->
    </div>
  </div>
</div>

<footer class="footer">
  <p><strong>SENA</strong> &middot; Centro CIMM Boyac&aacute; &middot; Programa ADSO &middot; 2026</p>
  <p style="margin-top:.3rem">Patrones: MVC &middot; DAO &middot; Front Controller &middot; Filter Chain</p>
</footer>

<script>
// Configuración de paginación
const librosPorPagina = <%= librosPorPagina %>;
const totalLibros = <%= totalLibros %>;
const totalPaginas = <%= totalPaginas %>;
let paginaActual = 1;
let mostrarTodos = false;

// Generar estrellas
const starsEl = document.getElementById('stars');
for (let i = 0; i < 100; i++) {
  const s = document.createElement('div');
  s.className = 'star';
  const sz = Math.random() * 3 + 1;
  s.style.cssText = 'width:' + sz + 'px;height:' + sz + 'px;top:' + Math.random() * 100 + '%;left:' + Math.random() * 100 + '%;animation-duration:' + (2 + Math.random() * 4) + 's;animation-delay:' + Math.random() * 4 + 's';
  starsEl.appendChild(s);
}

// Generar lluvia
function generarLluvia() {
  const container = document.getElementById('rainContainer');
  container.innerHTML = '';
  for (let i = 0; i < 60; i++) {
    const drop = document.createElement('div');
    drop.className = 'raindrop';
    drop.style.cssText = 'left:' + Math.random() * 100 + '%;animation-duration:' + (0.8 + Math.random() * 0.4) + 's;animation-delay:' + Math.random() * 2 + 's';
    container.appendChild(drop);
  }
}
generarLluvia();

// Tema switcher
function setTema(tema) {
  document.body.classList.remove('modo-atardecer', 'modo-amanecer');
  document.querySelectorAll('.tema-btn').forEach(b => b.classList.remove('active'));
  
  if (tema === 'atardecer') {
    document.body.classList.add('modo-atardecer');
    document.querySelectorAll('.tema-btn')[1].classList.add('active');
  } else if (tema === 'amanecer') {
    document.body.classList.add('modo-amanecer');
    document.querySelectorAll('.tema-btn')[2].classList.add('active');
  } else {
    document.querySelectorAll('.tema-btn')[0].classList.add('active');
  }
  
  localStorage.setItem('bibliotecaTema', tema);
}

// Cargar tema guardado
const temaGuardado = localStorage.getItem('bibliotecaTema') || 'oscuro';
setTema(temaGuardado);

// Búho sigue cursor
document.addEventListener('mousemove', e => {
  document.querySelectorAll('.buho-pupila').forEach(p => {
    const r = p.getBoundingClientRect();
    const a = Math.atan2(e.clientY - (r.top + r.height / 2), e.clientX - (r.left + r.width / 2));
    p.style.transform = 'translate(' + (Math.cos(a) * 3) + 'px,' + (Math.sin(a) * 3) + 'px)';
  });
});

// Scroll top
window.addEventListener('scroll', () => {
  document.getElementById('scrollTop').classList.toggle('visible', scrollY > 400);
});

// Gatito: cambia de cara
const g = document.getElementById('gatito');
const caras = ['&#128049;', '&#128568;', '&#128570;', '&#128008;', '&#128571;', '&#128576;'];
let ci = 0;
setInterval(() => { ci = (ci + 1) % caras.length; g.innerHTML = caras[ci]; }, 3000);

// Carrusel - velocidad más lenta
let carruselPausado = false;
function pausarCarrusel() {
  const track = document.getElementById('carouselTrack');
  if (carruselPausado) {
    track.style.animationPlayState = 'running';
  } else {
    track.style.animationPlayState = 'paused';
  }
  carruselPausado = !carruselPausado;
}

// PAGINACIÓN
function actualizarPaginacion() {
  const cards = document.querySelectorAll('.libro-card');
  const inicio = (paginaActual - 1) * librosPorPagina;
  const fin = inicio + librosPorPagina;
  
  cards.forEach((card, i) => {
    if (mostrarTodos) {
      card.style.display = 'block';
    } else {
      card.style.display = (i >= inicio && i < fin) ? 'block' : 'none';
    }
  });
  
  document.getElementById('paginaInfo').innerHTML = mostrarTodos 
    ? 'Mostrando todos (' + totalLibros + ')'
    : 'P&aacute;gina ' + paginaActual + ' de ' + totalPaginas;
  
  document.getElementById('btnPrev').classList.toggle('disabled', paginaActual <= 1 || mostrarTodos);
  document.getElementById('btnNext').classList.toggle('disabled', paginaActual >= totalPaginas || mostrarTodos);
  document.getElementById('btnVerMas').style.display = mostrarTodos ? 'none' : 'inline-flex';
}

function cambiarPagina(delta) {
  if (mostrarTodos) return;
  const nuevaPagina = paginaActual + delta;
  if (nuevaPagina >= 1 && nuevaPagina <= totalPaginas) {
    paginaActual = nuevaPagina;
    actualizarPaginacion();
    // Scroll suave al catálogo
    document.getElementById('catalogo').scrollIntoView({ behavior: 'smooth', block: 'start' });
  }
}

function verTodos() {
  mostrarTodos = true;
  actualizarPaginacion();
}

// FILTROS
function filtrar() {
  const q = document.getElementById('busqueda').value.toLowerCase();
  const est = document.getElementById('filtroEstado').value;
  const cat = document.getElementById('filtroCategoria').value;
  const cards = document.querySelectorAll('.libro-card');
  let vis = 0;
  
  cards.forEach(c => {
    const titulo = c.dataset.titulo || '';
    const autor = c.dataset.autor || '';
    const isbn = c.dataset.isbn || '';
    const estado = c.dataset.estado || '';
    const categoria = c.dataset.categoria || '';
    const matchQ = !q || titulo.includes(q) || autor.includes(q) || isbn.includes(q);
    const matchE = !est || estado === est;
    const matchC = !cat || categoria === cat;
    const show = matchQ && matchE && matchC;
    c.style.display = show ? '' : 'none';
    if (show) vis++;
  });
  
  document.getElementById('sinResultados').style.display = vis === 0 ? 'block' : 'none';
  document.getElementById('paginacion').style.display = (q || est || cat) ? 'none' : 'flex';
}

// MODAL
function abrirModal(titulo, autores, categoria, editorial, anio, paginas, isbn, estado, desc, portada, idLibro) {
  const logueado = <%= logueado ? "true" : "false" %>;
  const ctx = '<%= request.getContextPath() %>';
  let portadaHtml = portada
    ? '<img class="modal-portada" src="' + portada + '" alt="' + titulo + '" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'"><div class="modal-portada-fallback" style="display:none">&#128218;</div>'
    : '<div class="modal-portada-fallback">&#128218;</div>';
  let estadoHtml = estado === 'disponible'
    ? '<span class="modal-estado-disp">&#10003; Disponible para pr&eacute;stamo</span>'
    : '<span class="modal-estado-pres">&#128228; Actualmente prestado</span>';
  let btnPrest = logueado && estado === 'disponible'
    ? '<a href="' + ctx + '/prestamo?accion=nuevo" class="modal-btn-prest">&#128203; Solicitar pr&eacute;stamo</a>'
    : (!logueado ? '<a href="' + ctx + '/login" class="modal-btn-prest">&#128274; Ingresar para pedir</a>' : '');
  document.getElementById('modalContenido').innerHTML =
    portadaHtml +
    '<div class="modal-datos">' +
      '<div class="modal-titulo">' + titulo + '</div>' +
      '<div class="modal-autor">&#9997;&#65039; ' + autores + '</div>' +
      '<div class="modal-chips">' +
        '<span class="modal-chip mc-cat">&#128193; ' + categoria + '</span>' +
        '<span class="modal-chip mc-ed">&#127970; ' + editorial + '</span>' +
        (anio ? '<span class="modal-chip mc-anio">&#128197; ' + anio + '</span>' : '') +
      '</div>' +
      estadoHtml +
      '<div class="modal-desc">' + desc + '</div>' +
      '<div class="modal-meta">' +
        '<div class="modal-meta-item"><div class="modal-meta-label">ISBN</div><div class="modal-meta-val">' + (isbn || '—') + '</div></div>' +
        '<div class="modal-meta-item"><div class="modal-meta-label">P&aacute;ginas</div><div class="modal-meta-val">' + (paginas > 0 ? paginas : '—') + '</div></div>' +
        '<div class="modal-meta-item"><div class="modal-meta-label">A&ntilde;o</div><div class="modal-meta-val">' + (anio || '—') + '</div></div>' +
        '<div class="modal-meta-item"><div class="modal-meta-label">Categor&iacute;a</div><div class="modal-meta-val">' + categoria + '</div></div>' +
      '</div>' +
      btnPrest +
    '</div>';
  document.getElementById('modalOverlay').classList.add('active');
  document.body.style.overflow = 'hidden';
}

function cerrarModal(e) { if (e.target === document.getElementById('modalOverlay')) cerrarModalBtn(); }
function cerrarModalBtn() {
  document.getElementById('modalOverlay').classList.remove('active');
  document.body.style.overflow = '';
}
document.addEventListener('keydown', e => { if (e.key === 'Escape') cerrarModalBtn(); });

// Formulario de contacto
function enviarContacto() {
  const n = document.getElementById('cNombre').value;
  const e = document.getElementById('cEmail').value;
  const m = document.getElementById('cMensaje').value;
  if (!n || !e || !m) { alert('Por favor completa todos los campos.'); return; }
  alert('¡Gracias ' + n + '! Tu mensaje ha sido enviado.');
  document.getElementById('cNombre').value = '';
  document.getElementById('cEmail').value = '';
  document.getElementById('cMensaje').value = '';
}

// Inicializar paginación
actualizarPaginacion();
</script>

<script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
<script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>


</body>
</html>
