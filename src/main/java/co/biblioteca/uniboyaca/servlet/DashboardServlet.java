package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.*;
import co.biblioteca.uniboyaca.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(name="DashboardServlet", urlPatterns={"/dashboard"})
public class DashboardServlet extends HttpServlet {

    private LibroDAO       libroDAO;
    private UsuarioDAO     usuarioDAO;
    private PrestamoDAO    prestamoDAO;
    private MultaDAO       multaDAO;
    private NotificacionDAO notifDAO;

    @Override
    public void init() throws ServletException {
        libroDAO    = new LibroDAO();
        usuarioDAO  = new UsuarioDAO();
        prestamoDAO = new PrestamoDAO();
        multaDAO    = new MultaDAO();
        notifDAO    = new NotificacionDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        Usuario u = (Usuario) req.getSession(false).getAttribute("usuarioLogueado");
        String tipo = u.getTipoUsuario();
        try {
            if("ADMIN".equals(tipo)){
                req.setAttribute("totalLibros",      libroDAO.contarTotal());
                req.setAttribute("librosDisponibles",libroDAO.contarDisponibles());
                req.setAttribute("totalUsuarios",    usuarioDAO.contarTotal());
                req.setAttribute("prestamosActivos", prestamoDAO.contarActivos());
                req.setAttribute("multasPendientes", multaDAO.contarPendientes());
                req.setAttribute("solicitudesPendientes", prestamoDAO.contarPendientes());
                req.setAttribute("notificaciones",   notifDAO.listarNoLeidas());
                req.setAttribute("ultimosPrestamos", prestamoDAO.listarActivos());
            } else if("DOCENTE".equals(tipo)){
                req.setAttribute("prestamosEstudiantes", prestamoDAO.listarDeEstudiantes());
                req.setAttribute("totalLibros",       libroDAO.contarTotal());
                req.setAttribute("librosDisponibles", libroDAO.contarDisponibles());
                // Cargar multas y prestamos propios del docente
                req.setAttribute("misPrestamosDocente", prestamoDAO.listarPorUsuario(u.getIdUsuario()));
                req.setAttribute("misMultasDocente",    multaDAO.listarPorUsuario(u.getIdUsuario()));
            } else {
                // ESTUDIANTE — solo sus datos
                req.setAttribute("misPrestamos", prestamoDAO.listarPorUsuario(u.getIdUsuario()));
                req.setAttribute("misMulias",    multaDAO.listarPorUsuario(u.getIdUsuario()));
            }
            req.getRequestDispatcher("/WEB-INF/vistas/dashboard.jsp").forward(req,res);
        } catch(SQLException e){
            req.setAttribute("mensajeError",e.getMessage());
            req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req,res);
        }
    }
}
