package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.MultaDAO;
import co.biblioteca.uniboyaca.dao.PrestamoDAO;
import co.biblioteca.uniboyaca.model.Multa;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

/**
 * Servlet de Multas — Front Controller.
 * GET  listar | nuevo | pagar | eliminar
 * POST insertar
 */
@WebServlet(name = "MultaServlet", urlPatterns = {"/multa"})
public class MultaServlet extends HttpServlet {

    private MultaDAO    multaDAO;
    private PrestamoDAO prestamoDAO;

    @Override
    public void init() throws ServletException {
        multaDAO    = new MultaDAO();
        prestamoDAO = new PrestamoDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));

        try {
            switch (accion) {
                case "generarAuto":
                    // Solo admin
                    HttpSession gSes = req.getSession(false);
                    co.biblioteca.uniboyaca.model.Usuario gUsu = gSes!=null?(co.biblioteca.uniboyaca.model.Usuario)gSes.getAttribute("usuarioLogueado"):null;
                    if(gUsu==null||!"ADMIN".equals(gUsu.getTipoUsuario())){
                        req.setAttribute("error","Solo el administrador puede generar multas automáticas.");
                        listarYEnviar(req,res); return;
                    }
                    multaDAO.generarMultasAutomaticas();
                    // Sincronizar tarifa en sesión
                    double tarifaActual = multaDAO.obtenerTarifaActual();
                    req.getSession(true).setAttribute("tarifaMulta", tarifaActual);
                    req.setAttribute("exito", "Multas automáticas generadas correctamente.");
                    listarYEnviar(req, res);
                    break;

                case "nuevo":
                    // Solo admin puede crear multas
                    HttpSession mSes = req.getSession(false);
                    co.biblioteca.uniboyaca.model.Usuario mUsu = mSes!=null?(co.biblioteca.uniboyaca.model.Usuario)mSes.getAttribute("usuarioLogueado"):null;
                    if(mUsu==null||!"ADMIN".equals(mUsu.getTipoUsuario())){
                        req.setAttribute("error","Solo el administrador puede registrar multas.");
                        listarYEnviar(req,res); return;
                    }
                    req.setAttribute("prestamos", prestamoDAO.listarActivos());
                    req.getRequestDispatcher("/WEB-INF/vistas/multaFormulario.jsp").forward(req, res);
                    break;

                case "pagar":
                    multaDAO.pagarMulta(parsearId(req.getParameter("id")));
                    req.setAttribute("exito", "Multa pagada correctamente.");
                    listarYEnviar(req, res);
                    break;

                case "eliminar":
                    multaDAO.eliminar(parsearId(req.getParameter("id")));
                    req.setAttribute("exito", "Multa eliminada.");
                    listarYEnviar(req, res);
                    break;

                default:
                    listarYEnviar(req, res);
            }
        } catch (SQLException e) {
            req.setAttribute("mensajeError", e.getMessage());
            req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));
        try {
            if ("cambiarTarifa".equals(accion)) {
                String nuevaTarifaStr = v(req.getParameter("nuevaTarifa"));
                double nuevaTarifa = 500.0;
                try { nuevaTarifa = Double.parseDouble(nuevaTarifaStr); } catch (NumberFormatException ignored) {}
                if (nuevaTarifa < 100) nuevaTarifa = 100;
                multaDAO.actualizarTarifa(nuevaTarifa);
                // Guardar en sesión para mostrar en la vista
                req.getSession(true).setAttribute("tarifaMulta", nuevaTarifa);
                req.setAttribute("exito", "Tarifa actualizada a $" + String.format("%,.0f", nuevaTarifa) + " por día.");
                listarYEnviar(req, res);
            } else {
                // Insertar multa manual
                Multa m = new Multa();
                m.setIdPrestamo(parsearId(req.getParameter("idPrestamo")));
                try { m.setMonto(Double.parseDouble(v(req.getParameter("monto")))); } catch (NumberFormatException ignored) {}
                m.setFechaGeneracion(LocalDate.now());
                m.setEstado("PENDIENTE");
                multaDAO.insertar(m);
                req.setAttribute("exito", "Multa registrada correctamente.");
                listarYEnviar(req, res);
            }
        } catch (SQLException e) {
            req.setAttribute("mensajeError", e.getMessage());
            req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req, res);
        }
    }

    private void listarYEnviar(HttpServletRequest req, HttpServletResponse res) throws SQLException, ServletException, IOException {
        javax.servlet.http.HttpSession s = req.getSession(true);
        co.biblioteca.uniboyaca.model.Usuario u = (co.biblioteca.uniboyaca.model.Usuario) s.getAttribute("usuarioLogueado");
        if(u!=null && "ESTUDIANTE".equals(u.getTipoUsuario())){
            req.setAttribute("multas", multaDAO.listarPorUsuario(u.getIdUsuario()));
        } else {
            req.setAttribute("multas", multaDAO.listarTodos());
        }
        // Cargar tarifa desde BD y sincronizar en sesión
        if (s.getAttribute("tarifaMulta") == null) {
            s.setAttribute("tarifaMulta", multaDAO.obtenerTarifaActual());
        }
        req.getRequestDispatcher("/WEB-INF/vistas/multaListado.jsp").forward(req, res);
    }

    private String v(String s) { return s != null ? s.trim() : ""; }
    private int parsearId(String s) { try { return Integer.parseInt(s); } catch (Exception e) { return -1; } }
}