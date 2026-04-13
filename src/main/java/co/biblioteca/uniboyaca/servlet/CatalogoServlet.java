package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.AutorDAO;
import co.biblioteca.uniboyaca.dao.CategoriaDAO;
import co.biblioteca.uniboyaca.dao.EditorialDAO;
import co.biblioteca.uniboyaca.model.Autor;
import co.biblioteca.uniboyaca.model.Categoria;
import co.biblioteca.uniboyaca.model.Editorial;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;


@WebServlet(name = "CatalogoServlet", urlPatterns = {"/autor", "/editorial", "/categoria"})
public class CatalogoServlet extends HttpServlet {

    private AutorDAO     autorDAO;
    private EditorialDAO editorialDAO;
    private CategoriaDAO categoriaDAO;

    @Override
    public void init() throws ServletException {
        autorDAO     = new AutorDAO();
        editorialDAO = new EditorialDAO();
        categoriaDAO = new CategoriaDAO();
    }

    // ─────────────────── GET ───────────────────

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!esAdmin(req, res)) return;

        String entidad = entidad(req);
        String accion  = v(req.getParameter("accion"));

        try {
            switch (accion) {
                case "nuevo":
                    req.getRequestDispatcher(formulario(entidad)).forward(req, res);
                    break;

                case "editar":
                    cargarParaEditar(req, res, entidad);
                    break;

                case "eliminar":
                    eliminar(req, entidad);
                    req.setAttribute("exito", nombre(entidad) + " eliminado/a correctamente.");
                    listarYEnviar(req, res, entidad);
                    break;

                default:
                    listarYEnviar(req, res, entidad);
            }
        } catch (SQLException e) {
            error500(req, res, e);
        }
    }

    // ─────────────────── POST ──────────────────

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!esAdmin(req, res)) return;

        String entidad = entidad(req);
        String accion  = v(req.getParameter("accion"));

        try {
            switch (accion) {
                case "insertar":
                    insertar(req, entidad);
                    req.setAttribute("exito", nombre(entidad) + " registrado/a correctamente.");
                    listarYEnviar(req, res, entidad);
                    break;

                case "actualizar":
                    actualizar(req, entidad);
                    req.setAttribute("exito", nombre(entidad) + " actualizado/a correctamente.");
                    listarYEnviar(req, res, entidad);
                    break;

                default:
                    listarYEnviar(req, res, entidad);
            }
        } catch (SQLException e) {
            error500(req, res, e);
        }
    }

    // ─────────────────── LÓGICA ────────────────

    private void listarYEnviar(HttpServletRequest req, HttpServletResponse res, String entidad)
            throws SQLException, ServletException, IOException {
        switch (entidad) {
            case "autor":
                req.setAttribute("autores", autorDAO.listarTodos());
                req.getRequestDispatcher("/WEB-INF/vistas/autorListado.jsp").forward(req, res);
                break;
            case "editorial":
                req.setAttribute("editoriales", editorialDAO.listarTodos());
                req.getRequestDispatcher("/WEB-INF/vistas/editorialListado.jsp").forward(req, res);
                break;
            default:
                req.setAttribute("categorias", categoriaDAO.listarTodos());
                req.getRequestDispatcher("/WEB-INF/vistas/categoriaListado.jsp").forward(req, res);
        }
    }

    private void cargarParaEditar(HttpServletRequest req, HttpServletResponse res, String entidad)
            throws SQLException, ServletException, IOException {
        int id = parsearId(req.getParameter("id"));
        switch (entidad) {
            case "autor":
                Autor a = autorDAO.buscarPorId(id);
                if (a == null) { req.setAttribute("error", "Autor no encontrado."); listarYEnviar(req, res, entidad); return; }
                req.setAttribute("autor", a);
                break;
            case "editorial":
                Editorial e = editorialDAO.buscarPorId(id);
                if (e == null) { req.setAttribute("error", "Editorial no encontrada."); listarYEnviar(req, res, entidad); return; }
                req.setAttribute("editorial", e);
                break;
            default:
                Categoria c = categoriaDAO.buscarPorId(id);
                if (c == null) { req.setAttribute("error", "Categoría no encontrada."); listarYEnviar(req, res, entidad); return; }
                req.setAttribute("categoria", c);
        }
        req.setAttribute("modoEdicion", true);
        req.getRequestDispatcher(formulario(entidad)).forward(req, res);
    }

    private void insertar(HttpServletRequest req, String entidad) throws SQLException {
        switch (entidad) {
            case "autor":
                Autor a = new Autor();
                a.setNombres(v(req.getParameter("nombres")));
                a.setApellidos(v(req.getParameter("apellidos")));
                a.setNacionalidad(v(req.getParameter("nacionalidad")));
                String fn = v(req.getParameter("fechaNacimiento"));
                a.setFechaNacimiento(fn.isEmpty() ? null : Date.valueOf(fn));
                autorDAO.insertar(a);
                break;
            case "editorial":
                Editorial e = new Editorial();
                e.setNombre(v(req.getParameter("nombre")));
                e.setPais(v(req.getParameter("pais")));
                e.setSitioWeb(v(req.getParameter("sitioWeb")));
                editorialDAO.insertar(e);
                break;
            default:
                Categoria c = new Categoria();
                c.setNombre(v(req.getParameter("nombre")));
                c.setDescripcion(v(req.getParameter("descripcion")));
                categoriaDAO.insertar(c);
        }
    }

    private void actualizar(HttpServletRequest req, String entidad) throws SQLException {
        int id = parsearId(req.getParameter("id"));
        switch (entidad) {
            case "autor":
                Autor a = new Autor();
                a.setIdAutor(id);
                a.setNombres(v(req.getParameter("nombres")));
                a.setApellidos(v(req.getParameter("apellidos")));
                a.setNacionalidad(v(req.getParameter("nacionalidad")));
                String fn = v(req.getParameter("fechaNacimiento"));
                a.setFechaNacimiento(fn.isEmpty() ? null : Date.valueOf(fn));
                autorDAO.actualizar(a);
                break;
            case "editorial":
                Editorial e = new Editorial();
                e.setIdEditorial(id);
                e.setNombre(v(req.getParameter("nombre")));
                e.setPais(v(req.getParameter("pais")));
                e.setSitioWeb(v(req.getParameter("sitioWeb")));
                editorialDAO.actualizar(e);
                break;
            default:
                Categoria c = new Categoria();
                c.setIdCategoria(id);
                c.setNombre(v(req.getParameter("nombre")));
                c.setDescripcion(v(req.getParameter("descripcion")));
                categoriaDAO.actualizar(c);
        }
    }

    private void eliminar(HttpServletRequest req, String entidad) throws SQLException {
        int id = parsearId(req.getParameter("id"));
        switch (entidad) {
            case "autor":    autorDAO.eliminar(id);    break;
            case "editorial": editorialDAO.eliminar(id); break;
            default:         categoriaDAO.eliminar(id);
        }
    }

    // ─────────────────── HELPERS ───────────────

    /** Detecta la entidad según el URI (/autor, /editorial, /categoria) */
    private String entidad(HttpServletRequest req) {
        String uri = req.getRequestURI();
        if (uri.endsWith("/autor"))     return "autor";
        if (uri.endsWith("/editorial")) return "editorial";
        return "categoria";
    }

    private String formulario(String entidad) {
        switch (entidad) {
            case "autor":     return "/WEB-INF/vistas/autorFormulario.jsp";
            case "editorial": return "/WEB-INF/vistas/editorialFormulario.jsp";
            default:          return "/WEB-INF/vistas/categoriaFormulario.jsp";
        }
    }

    private String nombre(String entidad) {
        switch (entidad) {
            case "autor":     return "Autor";
            case "editorial": return "Editorial";
            default:          return "Categoría";
        }
    }

    /** Verifica que haya un admin en sesión; si no, redirige al login */
    private boolean esAdmin(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {
        HttpSession ses = req.getSession(false);
        if (ses == null || ses.getAttribute("usuarioLogueado") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return false;
        }
        co.biblioteca.uniboyaca.model.Usuario u =
                (co.biblioteca.uniboyaca.model.Usuario) ses.getAttribute("usuarioLogueado");
        if (!"ADMIN".equals(u.getTipoUsuario())) {
            try {
                req.setAttribute("mensajeError", "Acceso denegado. Solo el administrador puede gestionar el catálogo.");
                req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
            } catch (Exception ignored) {}
            return false;
        }
        return true;
    }

    private void error500(HttpServletRequest req, HttpServletResponse res, SQLException e)
            throws ServletException, IOException {
        req.setAttribute("mensajeError", e.getMessage());
        req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
    }

    private String v(String s) { return s != null ? s.trim() : ""; }
    private int parsearId(String s) { try { return Integer.parseInt(s); } catch (Exception e) { return -1; } }
}