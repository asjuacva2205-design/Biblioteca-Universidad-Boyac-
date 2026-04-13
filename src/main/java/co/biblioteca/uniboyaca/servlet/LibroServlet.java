package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.*;
import co.biblioteca.uniboyaca.model.*;
import co.biblioteca.uniboyaca.dao.AutorDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet de Libros — Patron Front Controller.
 * Enrutamiento por parametro 'accion'.
 * GET  listar | nuevo | editar | eliminar | buscar
 * POST insertar | actualizar
 */
@WebServlet(name = "LibroServlet", urlPatterns = {"/libro"})
public class LibroServlet extends HttpServlet {

    private LibroDAO     libroDAO;
    private CategoriaDAO categoriaDAO;
    private EditorialDAO editorialDAO;
    private AutorDAO     autorDAO;

    @Override
    public void init() throws ServletException {
        libroDAO     = new LibroDAO();
        categoriaDAO = new CategoriaDAO();
        editorialDAO = new EditorialDAO();
        autorDAO     = new AutorDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));

        try {
            switch (accion) {
                case "nuevo":
                    // Si no hay sesion, redirigir al login
                    HttpSession sesion = req.getSession(false);
                    if(sesion == null || sesion.getAttribute("usuarioLogueado")==null){
                        res.sendRedirect(req.getContextPath()+"/login");
                        return;
                    }
                    soloAdmin(req, res);
                    if (res.isCommitted()) return;
                    cargarAuxiliares(req);
                    reenviar(req, res, "/WEB-INF/vistas/libroFormulario.jsp");
                    break;

                case "editar":
                    soloAdmin(req, res);
                    if (res.isCommitted()) return;
                    Libro lb = libroDAO.buscarPorId(parsearId(req.getParameter("id")));
                    if (lb == null) { req.setAttribute("error", "Libro no encontrado."); listarYEnviar(req, res); return; }
                    req.setAttribute("libro", lb);
                    req.setAttribute("modoEdicion", true);
                    int idAutorActual = libroDAO.obtenerAutorDeLibro(lb.getIdLibro());
                    req.setAttribute("idAutorLibro", idAutorActual);
                    cargarAuxiliares(req);
                    reenviar(req, res, "/WEB-INF/vistas/libroFormulario.jsp");
                    break;

                case "eliminar":
                    soloAdmin(req, res);
                    if (res.isCommitted()) return;
                    boolean ok = libroDAO.eliminar(parsearId(req.getParameter("id")));
                    req.setAttribute(ok ? "exito" : "error", ok ? "Libro eliminado correctamente." : "No se pudo eliminar.");
                    listarYEnviar(req, res);
                    break;

                case "buscar":
                    String q = v(req.getParameter("q"));
                    List<Libro> res2 = q.isEmpty() ? libroDAO.listarTodos() : libroDAO.buscarPorTitulo(q);
                    req.setAttribute("libros", res2);
                    req.setAttribute("queryBusqueda", q);
                    reenviar(req, res, "/WEB-INF/vistas/libroListado.jsp");
                    break;

                default:
                    listarYEnviar(req, res);
            }
        } catch (SQLException e) { error500(req, res, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        soloAdmin(req, res);
        if (res.isCommitted()) return;
        String accion = v(req.getParameter("accion"));

        try {
            switch (accion) {
                case "insertar":
                    Libro nuevo = construir(req);
                    int idAutorNuevo = obtenerIdAutor(req);
                    String val = validar(nuevo, idAutorNuevo);
                    if (!val.isEmpty()) { req.setAttribute("error", val); req.setAttribute("libro", nuevo); cargarAuxiliares(req); reenviar(req, res, "/WEB-INF/vistas/libroFormulario.jsp"); return; }
                    if (libroDAO.insertar(nuevo)) {
                        if (idAutorNuevo > 0) {
                            libroDAO.insertarLibroAutor(nuevo.getIdLibro(), idAutorNuevo);
                        }
                        req.setAttribute("exito", "Libro registrado correctamente.");
                    } else {
                        req.setAttribute("error", "No se pudo registrar el libro.");
                    }
                    listarYEnviar(req, res);
                    break;

                case "actualizar":
                    Libro edit = construir(req);
                    edit.setIdLibro(parsearId(req.getParameter("id")));
                    int idAutorEdit = obtenerIdAutor(req);
                    if (libroDAO.actualizar(edit)) {
                        if (idAutorEdit > 0) {
                            libroDAO.insertarLibroAutor(edit.getIdLibro(), idAutorEdit);
                        }
                        req.setAttribute("exito", "Libro actualizado correctamente.");
                    } else {
                        req.setAttribute("error", "No se pudo actualizar el libro.");
                    }
                    listarYEnviar(req, res);
                    break;

                default:
                    res.sendRedirect(req.getContextPath() + "/libro?accion=listar");
            }
        } catch (SQLException e) { error500(req, res, e); }
    }

    private void listarYEnviar(HttpServletRequest req, HttpServletResponse res) throws SQLException, ServletException, IOException {
        req.setAttribute("libros", libroDAO.listarTodos());
        reenviar(req, res, "/WEB-INF/vistas/libroListado.jsp");
    }

    private void cargarAuxiliares(HttpServletRequest req) throws SQLException {
        req.setAttribute("categorias", categoriaDAO.listarTodos());
        req.setAttribute("editoriales", editorialDAO.listarTodos());
        req.setAttribute("autores", autorDAO.listarTodos());
    }

    private Libro construir(HttpServletRequest req) {
        Libro l = new Libro();
        l.setTitulo(v(req.getParameter("titulo")));
        l.setIsbn(v(req.getParameter("isbn")));
        l.setIdCategoria(parsearId(req.getParameter("idCategoria")));
        l.setIdEditorial(parsearId(req.getParameter("idEditorial")));
        l.setPortadaUrl(v(req.getParameter("portadaUrl")));
        l.setDescripcion(v(req.getParameter("descripcion")));
        try { l.setAnioPublicacion(Integer.parseInt(v(req.getParameter("anioPublicacion")))); } catch (NumberFormatException e) { l.setAnioPublicacion(0); }
        try { l.setNumeroPaginas(Integer.parseInt(v(req.getParameter("numeroPaginas")))); } catch (NumberFormatException e) { l.setNumeroPaginas(0); }
        return l;
    }
    
    private int obtenerIdAutor(HttpServletRequest req) {
        return parsearId(req.getParameter("idAutor"));
    }

    private String validar(Libro l, int idAutor) {
        if (l.getTitulo().isEmpty()) return "El titulo es obligatorio.";
        if (l.getIsbn().isEmpty())   return "El ISBN es obligatorio.";
        if (l.getIdEditorial() <= 0) return "Selecciona una editorial.";
        if (l.getIdCategoria() <= 0) return "Selecciona una categoria.";
        if (idAutor <= 0) return "Selecciona un autor.";
        return "";
    }

    private void soloAdmin(HttpServletRequest req, HttpServletResponse res) throws IOException, ServletException {
        HttpSession ses = req.getSession(false);
        if (ses == null || ses.getAttribute("usuarioLogueado") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        String tipo = (String) ses.getAttribute("tipoUsuario");
        if (!"ADMIN".equalsIgnoreCase(tipo)) {
            req.setAttribute("error", "Acceso denegado. Solo el administrador puede realizar esta accion.");
            try { req.getRequestDispatcher("/WEB-INF/vistas/libroListado.jsp").forward(req, res); } catch (Exception ignored) {}
        }
    }

    private void reenviar(HttpServletRequest req, HttpServletResponse res, String vista) throws ServletException, IOException {
        req.getRequestDispatcher(vista).forward(req, res);
    }

    private void error500(HttpServletRequest req, HttpServletResponse res, SQLException e) throws ServletException, IOException {
        req.setAttribute("mensajeError", e.getMessage());
        req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
    }

    private String v(String s) { return s != null ? s.trim() : ""; }
    private int parsearId(String s) { try { return Integer.parseInt(s); } catch (Exception e) { return -1; } }
}
