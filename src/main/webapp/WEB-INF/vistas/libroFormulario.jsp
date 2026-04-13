<%@ page import="co.biblioteca.uniboyaca.model.*,java.util.*" contentType="text/html;charset=UTF-8" language="java" %>
<%
    Libro lb = (Libro) request.getAttribute("libro");
    Boolean modoEdic = (Boolean) request.getAttribute("modoEdicion");
    String error = (String) request.getAttribute("error");
    String nombre = (String) session.getAttribute("nombreUsuario");
    List<Categoria> cats = (List<Categoria>) request.getAttribute("categorias");
    List<Editorial> edits = (List<Editorial>) request.getAttribute("editoriales");
    List<Autor> autores = (List<Autor>) request.getAttribute("autores");
    if (cats == null) {
        cats = new ArrayList<>();
    }
    if (edits == null) {
        edits = new ArrayList<>();
    }
    if (autores == null) {
        autores = new ArrayList<>();
    }
    boolean esEdit = Boolean.TRUE.equals(modoEdic) && lb != null;

    String vTitulo = esEdit && lb.getTitulo() != null ? lb.getTitulo() : "";
    String vIsbn = esEdit && lb.getIsbn() != null ? lb.getIsbn() : "";
    String vAnio = esEdit && lb.getAnioPublicacion() > 0 ? String.valueOf(lb.getAnioPublicacion()) : "";
    String vPags = esEdit && lb.getNumeroPaginas() > 0 ? String.valueOf(lb.getNumeroPaginas()) : "";
    String vPortada = esEdit && lb.getPortadaUrl() != null ? lb.getPortadaUrl() : "";
    String vDescripcion = esEdit && lb.getDescripcion() != null ? lb.getDescripcion() : "";
    int vCat = esEdit ? lb.getIdCategoria() : 0;
    int vEdit = esEdit ? lb.getIdEditorial() : 0;
    int vAutor = request.getAttribute("idAutorLibro") != null ? (int) request.getAttribute("idAutorLibro") : 0;
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
        <title><%= esEdit ? "Editar" : "Nuevo"%> Libro · Biblioteca URB</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="<%= request.getContextPath()%>/css/estilos.css">
    </head>
    <body>
        <header class="header">
            <a href="<%= request.getContextPath()%>/dashboard" class="header-brand">
                <span class="header-owl">&#129417;</span>
                <div><div class="header-title">Biblioteca URB</div></div>
            </a>
            <div class="header-user">
                <span class="user-chip">&#129417; <%= nombre%></span>
                <a href="<%= request.getContextPath()%>/logout" <a href="<%= request.getContextPath()%>/inicio.jsp" class="btn-logout" style="background:rgba(167,139,250,.15);border-color:rgba(167,139,250,.3);margin-right:.4rem">&#127968; Inicio</a>
                    <a href="<%= request.getContextPath()%>/logout" class="btn-logout">Salir</a>
            </div>
        </header>

        <div class="action-bar compact">
            <a href="<%= request.getContextPath()%>/libro" class="btn-back">&#8592; Volver al cat&aacute;logo</a>
            <h2 style="font-size:1.1rem;font-weight:700;color:var(--lila-palido)">
                <%= esEdit ? "&#9998; Editar: " + lb.getTitulo() : "&#128218; Registrar nuevo libro"%>
            </h2>
        </div>

        <% if (error != null && !error.isEmpty()) {%>
        <div class="alert alert-error" style="max-width:780px;margin:.8rem auto 0">&#9888; <%= error%></div>
        <% }%>

        <main class="main-container">
            <form action="<%= request.getContextPath()%>/libro?accion=<%= esEdit ? "actualizar" : "insertar"%>"
                  method="post" class="form-card needs-validation" novalidate>
                <% if (esEdit) {%><input type="hidden" name="id" value="<%= lb.getIdLibro()%>"><% }%>

                <div class="form-section">&#128218; Informaci&oacute;n del libro</div>
                <div class="form-row-1" style="margin-bottom:1rem">
                    <div class="form-group">
                        <label class="form-label">T&iacute;tulo <span class="req">*</span></label>
                        <input type="text" name="titulo" value="<%= vTitulo%>" class="form-control" placeholder="T&iacute;tulo del libro" required maxlength="200">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">ISBN <span class="req">*</span></label>
                        <input type="text" name="isbn" value="<%= vIsbn%>" class="form-control" placeholder="ISBN-XXXX" required maxlength="20">
                    </div>
                    <div class="form-group">
                        <label class="form-label">A&ntilde;o de publicaci&oacute;n</label>
                        <input type="number" name="anioPublicacion" value="<%= vAnio%>" class="form-control" placeholder="2024" min="1800" max="2099">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">N&uacute;mero de p&aacute;ginas</label>
                        <input type="number" name="numeroPaginas" value="<%= vPags%>" class="form-control" placeholder="300" min="1">
                    </div>
                    <div class="form-group"></div>
                </div>

                <div class="form-section">&#128221; Descripci&oacute;n del libro</div>
                <div class="form-row-1" style="margin-bottom:1rem">
                    <div class="form-group">
                        <label class="form-label">Descripci&oacute;n breve</label>
                        <textarea name="descripcion" class="form-control" rows="4" 
                                  placeholder="Escribe una breve descripci&oacute;n del libro (sinopsis, temas principales, etc.)"
                                  maxlength="1000" style="resize:vertical;min-height:100px"><%= vDescripcion%></textarea>
                        <small style="color:var(--texto-secundario)">M&aacute;ximo 1000 caracteres. Esta descripci&oacute;n ser&aacute; visible en el cat&aacute;logo.</small>
                    </div>
                </div>

                <div class="form-section">&#128100; Autor del libro</div>
                <div class="form-row-1" style="margin-bottom:1rem">
                    <div class="form-group">
                        <label class="form-label">Autor <span class="req">*</span></label>
                        <select name="idAutor" class="form-control" required>
                            <option value="">-- Seleccionar autor --</option>
                            <% for (Autor a : autores) {%>
                            <option value="<%= a.getIdAutor()%>" <%= a.getIdAutor() == vAutor ? "selected" : ""%>><%= a.getNombreCompleto()%> <% if (a.getNacionalidad() != null && !a.getNacionalidad().isEmpty()) {%>(<%= a.getNacionalidad()%>)<% } %></option>
                            <% }%>
                        </select>
                        <small style="color:var(--texto-secundario)">Selecciona el autor principal del libro.</small>
                    </div>
                </div>

                <div class="form-section">&#128247; Portada del libro</div>
                <div class="form-row-1" style="margin-bottom:1rem">
                    <div class="form-group">
                        <label class="form-label">URL de la imagen de portada</label>
                        <input type="url" name="portadaUrl" value="<%= vPortada%>"
                               class="form-control"
                               placeholder="https://ejemplo.com/portada.jpg"
                               maxlength="500"
                               id="inputPortada"
                               oninput="previsualizarPortada(this.value)">
                        <small style="color:var(--texto-secundario)">Ingresa una URL de imagen (JPG, PNG, WebP)</small>
                    </div>
                </div>

                <div id="contenedorPrevia" style="margin-bottom:1rem;display:<%= !vPortada.isEmpty() ? "block" : "none"%>">
                    <label class="form-label">Vista previa</label><br>
                    <img id="imgPrevia"
                         src="<%= !vPortada.isEmpty() ? vPortada : ""%>"
                         alt="Portada"
                         style="max-height:200px;max-width:160px;border-radius:8px;
                         border:2px solid rgba(167,139,250,.3);object-fit:cover;">
                </div>

                <div class="form-section">&#127970; Editorial y Categor&iacute;a</div>
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Editorial <span class="req">*</span></label>
                        <select name="idEditorial" class="form-control" required>
                            <option value="">-- Seleccionar --</option>
                            <% for (Editorial e : edits) {%>
                            <option value="<%= e.getIdEditorial()%>" <%= e.getIdEditorial() == vEdit ? "selected" : ""%>><%= e.getNombre()%></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Categor&iacute;a <span class="req">*</span></label>
                        <select name="idCategoria" class="form-control" required>
                            <option value="">-- Seleccionar --</option>
                            <% for (Categoria c : cats) {%>
                            <option value="<%= c.getIdCategoria()%>" <%= c.getIdCategoria() == vCat ? "selected" : ""%>><%= c.getNombre()%></option>
                            <% }%>
                        </select>
                    </div>
                </div>

                <div class="form-actions">
                    <a href="<%= request.getContextPath()%>/libro" class="btn-secondary">&#10005; Cancelar</a>
                    <button type="submit" class="btn-primary"><%= esEdit ? "&#128190; Guardar cambios" : "&#10003; Registrar libro"%></button>
                </div>
            </form>
        </main>

        <footer class="footer"><p>SENA &middot; Centro CIMM Boyac&aacute; &middot; <strong>ADSO</strong> &middot; 2026</p></footer>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>document.querySelectorAll('.needs-validation').forEach(f => f.addEventListener('submit', e => {
                    if (!f.checkValidity()) {
                        e.preventDefault();
                        e.stopPropagation();
                    }
                    f.classList.add('was-validated');
                }));</script>
        <script type="text/javascript">var Tawk_API = Tawk_API || {}, Tawk_LoadStart = new Date();
            (function () {
                var s1 = document.createElement("script"), s0 = document.getElementsByTagName("script")[0];
                s1.async = true;
                s1.src = 'https://embed.tawk.to/YOUR_TAWK_PROPERTY_ID/YOUR_WIDGET_ID';
                s1.charset = 'UTF-8';
                s1.setAttribute('crossorigin', '*');
                s0.parentNode.insertBefore(s1, s0);
            })();</script>

        <style>
            .gatito-f{
                position:fixed;
                bottom:90px;
                left:12px;
                z-index:50;
                font-size:2.2rem;
                cursor:pointer;
                animation:gf 3s ease-in-out infinite;
                filter:drop-shadow(0 2px 8px rgba(167,139,250,.4))
            }
            @keyframes gf{
                0%,100%{
                    transform:translateY(0) rotate(-5deg)
                }
                50%{
                    transform:translateY(-8px) rotate(5deg)
                }
            }
            .gatito-f:hover{
                transform:scale(1.3)
            }
        </style>
        <script>
            function previsualizarPortada(url) {
                var cont = document.getElementById('contenedorPrevia');
                var img = document.getElementById('imgPrevia');
                if (url && url.trim() !== '') {
                    img.src = url;
                    cont.style.display = 'block';
                } else {
                    cont.style.display = 'none';
                }
            }
        </script>
        <div class="gatito-f" title="Biblicat 🐱" onclick="this.textContent = ['🐱', '😸', '😺', '🐈', '😻'][Math.floor(Math.random() * 5)]">🐱</div>
        <script src="https://cdn.botpress.cloud/webchat/v3.6/inject.js"></script>
        <script src="https://files.bpcontent.cloud/2026/04/04/23/20260404232526-160DRZSQ.js" defer></script>
    </body></html>
