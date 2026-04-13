package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.UsuarioDAO;
import co.biblioteca.uniboyaca.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(name = "PerfilServlet", urlPatterns = {"/perfil"})
public class PerfilServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO;

    @Override
    public void init() throws ServletException { usuarioDAO = new UsuarioDAO(); }

    /** GET /perfil → muestra el perfil */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("usuarioLogueado") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        forward(req, res);
    }

    /**
     * POST /perfil?accion=info      → actualiza datos personales
     * POST /perfil?accion=password  → cambia contraseña
     */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("usuarioLogueado") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String accion = trim(req.getParameter("accion"));

        if ("info".equals(accion)) {
            procesarInfo(req, res, session);
        } else {
            procesarPassword(req, res, session);
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Actualizar información personal (nombres, apellidos, email, teléfono)
    // ─────────────────────────────────────────────────────────────────────────
    private void procesarInfo(HttpServletRequest req, HttpServletResponse res, HttpSession session)
            throws ServletException, IOException {

        Usuario u = (Usuario) session.getAttribute("usuarioLogueado");

        String nombres    = trim(req.getParameter("nombres"));
        String apellidos  = trim(req.getParameter("apellidos"));
        String email      = trim(req.getParameter("email"));
        String telefono   = trim(req.getParameter("telefono"));

        if (nombres.isEmpty() || apellidos.isEmpty()) {
            req.setAttribute("error",       "Los nombres y apellidos son obligatorios.");
            req.setAttribute("seccionActiva", "info");
            forward(req, res);
            return;
        }

        u.setNombres(nombres);
        u.setApellidos(apellidos);
        u.setEmail(email);
        u.setTelefono(telefono);

        try {
            boolean ok = usuarioDAO.actualizarPerfil(u);
            if (ok) {
                // Refrescar sesión con los datos nuevos
                session.setAttribute("usuarioLogueado", u);
                session.setAttribute("nombreUsuario",   u.getNombreCompleto());
                req.setAttribute("exito",        "¡Información personal actualizada correctamente!");
                req.setAttribute("seccionActiva", "info");
            } else {
                req.setAttribute("error",        "No se pudo actualizar la información. Intenta de nuevo.");
                req.setAttribute("seccionActiva", "info");
            }
        } catch (SQLException e) {
            req.setAttribute("error",        "Error de base de datos: " + e.getMessage());
            req.setAttribute("seccionActiva", "info");
        }

        forward(req, res);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Cambiar contraseña
    // ─────────────────────────────────────────────────────────────────────────
    private void procesarPassword(HttpServletRequest req, HttpServletResponse res, HttpSession session)
            throws ServletException, IOException {

        Usuario u = (Usuario) session.getAttribute("usuarioLogueado");

        String passwordActual  = trim(req.getParameter("passwordActual"));
        String passwordNueva   = trim(req.getParameter("passwordNueva"));
        String passwordConfirm = trim(req.getParameter("passwordConfirm"));

        if (passwordActual.isEmpty() || passwordNueva.isEmpty() || passwordConfirm.isEmpty()) {
            req.setAttribute("error",        "Todos los campos de contraseña son obligatorios.");
            req.setAttribute("seccionActiva", "password");
            forward(req, res);
            return;
        }

        if (passwordNueva.length() < 6) {
            req.setAttribute("error",        "La nueva contraseña debe tener al menos 6 caracteres.");
            req.setAttribute("seccionActiva", "password");
            forward(req, res);
            return;
        }

        if (!passwordNueva.equals(passwordConfirm)) {
            req.setAttribute("error",        "La nueva contraseña y la confirmación no coinciden.");
            req.setAttribute("seccionActiva", "password");
            forward(req, res);
            return;
        }

        try {
            Usuario verificado = usuarioDAO.autenticar(u.getDocumento(), passwordActual);
            if (verificado == null) {
                req.setAttribute("error",        "La contraseña actual es incorrecta.");
                req.setAttribute("seccionActiva", "password");
                forward(req, res);
                return;
            }

            boolean ok = usuarioDAO.cambiarPassword(u.getIdUsuario(), passwordNueva);
            if (ok) {
                u.setPassword(passwordNueva);
                session.setAttribute("usuarioLogueado", u);
                req.setAttribute("exito",        "¡Contraseña actualizada correctamente!");
                req.setAttribute("seccionActiva", "password");
            } else {
                req.setAttribute("error",        "No se pudo actualizar la contraseña. Intenta de nuevo.");
                req.setAttribute("seccionActiva", "password");
            }
        } catch (SQLException e) {
            req.setAttribute("error",        "Error de base de datos: " + e.getMessage());
            req.setAttribute("seccionActiva", "password");
        }

        forward(req, res);
    }

    private void forward(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/vistas/perfil.jsp").forward(req, res);
    }

    private String trim(String s) { return s != null ? s.trim() : ""; }
}