package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.UsuarioDAO;
import co.biblioteca.uniboyaca.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Servlet de autenticacion — Patron Front Controller.
 * GET  /login  → muestra formulario
 * POST /login  → valida credenciales
 * GET  /logout → cierra sesion
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login", "/logout"})
public class LoginServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO;

    @Override
    public void init() throws ServletException {
        usuarioDAO = new UsuarioDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if ("/logout".equals(req.getServletPath())) {
            HttpSession s = req.getSession(false);
            if (s != null) s.invalidate();
            res.sendRedirect(req.getContextPath() + "/login");
        } else {
            HttpSession s = req.getSession(false);
            if (s != null && s.getAttribute("usuarioLogueado") != null) {
                res.sendRedirect(req.getContextPath() + "/dashboard");
                return;
            }
            // Evitar que el navegador muestre página cacheada con error al usar "atrás"
            res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            res.setHeader("Pragma", "no-cache");
            res.setDateHeader("Expires", 0);
            req.getRequestDispatcher("/WEB-INF/vistas/login.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String documento = v(req.getParameter("documento"));
        String password  = v(req.getParameter("password"));

        try {
            Usuario u = usuarioDAO.autenticar(documento, password);
            if (u != null) {
                HttpSession session = req.getSession(true);
                session.setAttribute("usuarioLogueado", u);
                session.setAttribute("tipoUsuario",     u.getTipoUsuario());
                session.setAttribute("nombreUsuario",   u.getNombreCompleto());
                session.setMaxInactiveInterval(30 * 60);
                res.sendRedirect(req.getContextPath() + "/dashboard");
            } else {
                req.setAttribute("error", "Documento o contrasena incorrectos.");
                req.setAttribute("docIngresado", documento);
                req.getRequestDispatcher("/WEB-INF/vistas/login.jsp").forward(req, res);
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Error de conexion con la base de datos: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/vistas/login.jsp").forward(req, res);
        }
    }

    private String v(String s) { return s != null ? s.trim() : ""; }
}
