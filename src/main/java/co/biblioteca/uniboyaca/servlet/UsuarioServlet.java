package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.UsuarioDAO;
import co.biblioteca.uniboyaca.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(name = "UsuarioServlet", urlPatterns = {"/usuario"})
public class UsuarioServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO;

    @Override
    public void init() throws ServletException { usuarioDAO = new UsuarioDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));
        try {
            switch (accion) {
                case "nuevo":
                    req.getRequestDispatcher("/WEB-INF/vistas/usuarioFormulario.jsp").forward(req, res); break;
                case "editar":
                    Usuario u = usuarioDAO.buscarPorId(parsearId(req.getParameter("id")));
                    req.setAttribute("usuario", u);
                    req.setAttribute("modoEdicion", true);
                    req.getRequestDispatcher("/WEB-INF/vistas/usuarioFormulario.jsp").forward(req, res); break;
                case "eliminar":
                    usuarioDAO.eliminar(parsearId(req.getParameter("id")));
                    req.setAttribute("exito", "Usuario desactivado.");
                    listarYEnviar(req, res); break;
                case "perfil":
                    HttpSession sesion = req.getSession(false);
                    if (sesion == null || sesion.getAttribute("usuarioLogueado") == null) {
                        res.sendRedirect(req.getContextPath() + "/login");
                        return;
                    }
                    Usuario usuarioLogueado = (Usuario) sesion.getAttribute("usuarioLogueado");
                    Usuario usuarioActual = usuarioDAO.buscarPorId(usuarioLogueado.getIdUsuario());
                    req.setAttribute("usuario", usuarioActual);
                    req.getRequestDispatcher("/WEB-INF/vistas/perfil.jsp").forward(req, res);
                    break;
                default: listarYEnviar(req, res);
            }
        } catch (SQLException e) { error500(req, res, e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));
        try {
            if ("actualizarPerfil".equals(accion)) {
                // Actualizar perfil del usuario logueado
                HttpSession sesion = req.getSession(false);
                if (sesion == null || sesion.getAttribute("usuarioLogueado") == null) {
                    res.sendRedirect(req.getContextPath() + "/login");
                    return;
                }
                Usuario usuarioLogueado = (Usuario) sesion.getAttribute("usuarioLogueado");
                Usuario usuarioActual = usuarioDAO.buscarPorId(usuarioLogueado.getIdUsuario());
                
                // Actualizar solo los campos editables
                usuarioActual.setNombres(v(req.getParameter("nombres")));
                usuarioActual.setApellidos(v(req.getParameter("apellidos")));
                usuarioActual.setEmail(v(req.getParameter("email")));
                usuarioActual.setTelefono(v(req.getParameter("telefono")));
                
                usuarioDAO.actualizar(usuarioActual);
                
                // Actualizar datos de sesión
                sesion.setAttribute("nombreUsuario", usuarioActual.getNombreCompleto());
                sesion.setAttribute("usuarioLogueado", usuarioActual);
                
                req.setAttribute("exito", "Tu perfil ha sido actualizado correctamente.");
                req.setAttribute("usuario", usuarioActual);
                req.getRequestDispatcher("/WEB-INF/vistas/perfil.jsp").forward(req, res);
                return;
            }
            
            Usuario u = construir(req);
            if ("actualizar".equals(accion)) {
                u.setIdUsuario(parsearId(req.getParameter("id")));
                usuarioDAO.actualizar(u);
                req.setAttribute("exito", "Usuario actualizado.");
            } else {
                usuarioDAO.insertar(u);
                req.setAttribute("exito", "Usuario registrado correctamente.");
            }
            listarYEnviar(req, res);
        } catch (SQLException e) { error500(req, res, e); }
    }

    private void listarYEnviar(HttpServletRequest req, HttpServletResponse res) throws SQLException, ServletException, IOException {
        req.setAttribute("usuarios", usuarioDAO.listarTodos());
        req.getRequestDispatcher("/WEB-INF/vistas/usuarioListado.jsp").forward(req, res);
    }

    private Usuario construir(HttpServletRequest req) {
        Usuario u = new Usuario();
        u.setDocumento(v(req.getParameter("documento")));
        u.setNombres(v(req.getParameter("nombres")));
        u.setApellidos(v(req.getParameter("apellidos")));
        u.setEmail(v(req.getParameter("email")));
        u.setTelefono(v(req.getParameter("telefono")));
        u.setTipoUsuario(v(req.getParameter("tipoUsuario")));
        u.setEstado(v(req.getParameter("estado")));
        String pw = v(req.getParameter("password"));
        u.setPassword(pw.isEmpty() ? "biblo123" : pw);
        return u;
    }

    private void error500(HttpServletRequest req, HttpServletResponse res, SQLException e) throws ServletException, IOException {
        req.setAttribute("mensajeError", e.getMessage());
        req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
    }

    private String v(String s) { return s != null ? s.trim() : ""; }
    private int parsearId(String s) { try { return Integer.parseInt(s); } catch (Exception e) { return -1; } }
}
