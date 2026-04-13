package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.*;
import co.biblioteca.uniboyaca.model.*;
import co.biblioteca.uniboyaca.util.EmailUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;

/**
 * Servlet de Préstamos con flujo de aprobación.
 * ESTUDIANTE/DOCENTE: solicita → queda PENDIENTE
 * ADMIN: aprueba / rechaza / devuelve
 */
@WebServlet(name="PrestamoServlet", urlPatterns={"/prestamo"})
public class PrestamoServlet extends HttpServlet {

    private PrestamoDAO    prestamoDAO;
    private LibroDAO       libroDAO;
    private UsuarioDAO     usuarioDAO;
    private NotificacionDAO notifDAO;
    private MultaDAO        multaDAO;

    @Override
    public void init() throws ServletException {
        prestamoDAO = new PrestamoDAO();
        libroDAO    = new LibroDAO();
        usuarioDAO  = new UsuarioDAO();
        notifDAO    = new NotificacionDAO();
        multaDAO    = new MultaDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));
        Usuario usuLogueado = (Usuario) req.getSession(false).getAttribute("usuarioLogueado");
        String tipo = usuLogueado.getTipoUsuario();

        try {
            switch(accion) {
                case "nuevo":
                    // Redirige al formulario de solicitud
                    req.setAttribute("librosDisponibles", libroDAO.listarDisponibles());
                    if("ADMIN".equals(tipo)) {
                        req.setAttribute("usuarios", usuarioDAO.listarActivos());
                    } else {
                        // Para docente/estudiante: pasar su propio nombre y id
                        int idUsuNuevo = usuLogueado.getIdUsuario();
                        req.setAttribute("usuarioNombre", usuLogueado.getNombreCompleto());
                        req.setAttribute("usuarioId", idUsuNuevo);
                        
                        // VALIDACIÓN: Verificar si tiene multas pendientes ANTES de mostrar formulario
                        if(multaDAO.tieneMultasPendientes(idUsuNuevo)){
                            double totalMulta = multaDAO.totalMultasPendientes(idUsuNuevo);
                            req.setAttribute("bloqueo", "MULTA");
                            req.setAttribute("mensajeBloqueo", "Tienes una multa pendiente de $" + String.format("%.0f", totalMulta) + ". Debes pagarla antes de solicitar un nuevo préstamo.");
                        }
                        
                        // VALIDACIÓN: Verificar si ya tiene préstamo activo
                        if(prestamoDAO.tienePrestamoActivo(idUsuNuevo)){
                            req.setAttribute("bloqueo", "PRESTAMO");
                            req.setAttribute("mensajeBloqueo", "Ya tienes un libro en préstamo o una solicitud pendiente. Debes devolverlo antes de solicitar otro.");
                        }
                    }
                    reenviar(req,res,"/WEB-INF/vistas/prestamoFormulario.jsp");
                    break;

                case "aprobar":
                    soloAdmin(req,res,tipo); if(res.isCommitted()) return;
                    int idAp = parsId(req.getParameter("id"));
                    Prestamo pAp = prestamoDAO.buscarPorId(idAp);
                    if(pAp!=null) {
                        prestamoDAO.aprobar(idAp);
                        notifDAO.marcarLeida(parsId(req.getParameter("idNotif")));
                        
                        // Notificar al usuario por correo
                        try {
                            Usuario usuarioPrestamo = usuarioDAO.buscarPorId(pAp.getIdUsuario());
                            Libro libroPrestamo = libroDAO.buscarPorId(pAp.getIdLibro());
                            if (usuarioPrestamo != null && libroPrestamo != null) {
                                EmailUtil.notificarPrestamoAprobado(
                                    usuarioPrestamo.getEmail(),
                                    usuarioPrestamo.getNombreCompleto(),
                                    libroPrestamo.getTitulo(),
                                    pAp.getFechaDevEsperadaStr()
                                );
                            }
                        } catch (Exception emailEx) {
                            System.err.println("[PrestamoServlet] Error enviando correo de aprobación: " + emailEx.getMessage());
                        }
                        
                        req.setAttribute("exito","Préstamo aprobado correctamente.");
                    }
                    listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario());
                    break;

                case "rechazar":
                    soloAdmin(req,res,tipo); if(res.isCommitted()) return;
                    int idRe = parsId(req.getParameter("id"));
                    prestamoDAO.rechazar(idRe);
                    notifDAO.marcarLeida(parsId(req.getParameter("idNotif")));
                    req.setAttribute("exito","Solicitud rechazada.");
                    listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario());
                    break;

                case "devolver":
                    soloAdmin(req,res,tipo); if(res.isCommitted()) return;
                    Prestamo pd = prestamoDAO.buscarPorId(parsId(req.getParameter("id")));
                    if(pd==null){ req.setAttribute("error","Préstamo no encontrado."); listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario()); return; }
                    req.setAttribute("prestamo",pd);
                    reenviar(req,res,"/WEB-INF/vistas/prestamoDevolucion.jsp");
                    break;

                case "eliminar":
                    soloAdmin(req,res,tipo); if(res.isCommitted()) return;
                    prestamoDAO.eliminar(parsId(req.getParameter("id")));
                    req.setAttribute("exito","Préstamo eliminado.");
                    listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario());
                    break;

                default:
                    listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario());
            }
        } catch(SQLException e){ error500(req,res,e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String accion = v(req.getParameter("accion"));
        Usuario usuLogueado = (Usuario) req.getSession(false).getAttribute("usuarioLogueado");
        String tipo = usuLogueado.getTipoUsuario();

        try {
            switch(accion) {
                case "insertar":
                    // Determinar el usuario del préstamo
                    int idUsu;
                    if("ADMIN".equals(tipo)) {
                        idUsu = parsId(req.getParameter("idUsuario"));
                    } else {
                        idUsu = usuLogueado.getIdUsuario();
                        
                        // VALIDACIÓN 1: Verificar si tiene multas pendientes
                        if(multaDAO.tieneMultasPendientes(idUsu)){
                            double totalMulta = multaDAO.totalMultasPendientes(idUsu);
                            req.setAttribute("bloqueo", "MULTA");
                            req.setAttribute("mensajeBloqueo", "Tienes una multa pendiente de $" + String.format("%.0f", totalMulta) + ". Debes pagarla antes de solicitar un nuevo préstamo.");
                            req.setAttribute("librosDisponibles", libroDAO.listarDisponibles());
                            req.setAttribute("usuarioNombre", usuLogueado.getNombreCompleto());
                            req.setAttribute("usuarioId", usuLogueado.getIdUsuario());
                            reenviar(req,res,"/WEB-INF/vistas/prestamoFormulario.jsp"); return;
                        }
                        
                        // VALIDACIÓN 2: Verificar si ya tiene préstamo activo o pendiente
                        if(prestamoDAO.tienePrestamoActivo(idUsu)){
                            req.setAttribute("bloqueo", "PRESTAMO");
                            req.setAttribute("mensajeBloqueo", "Ya tienes un libro en préstamo o una solicitud pendiente. Debes devolverlo antes de solicitar otro.");
                            req.setAttribute("librosDisponibles", libroDAO.listarDisponibles());
                            req.setAttribute("usuarioNombre", usuLogueado.getNombreCompleto());
                            req.setAttribute("usuarioId", usuLogueado.getIdUsuario());
                            reenviar(req,res,"/WEB-INF/vistas/prestamoFormulario.jsp"); return;
                        }
                    }
                    int dias=7;
                    try{ dias=Integer.parseInt(v(req.getParameter("diasPrestamo"))); }catch(NumberFormatException ignored){}
                    int idLibro = parsId(req.getParameter("idLibro"));

                    Prestamo nuevo=new Prestamo();
                    nuevo.setIdLibro(idLibro);
                    nuevo.setIdUsuario(idUsu);
                    nuevo.setFechaPrestamo(LocalDate.now());
                    nuevo.setFechaDevolucionEsperada(LocalDate.now().plusDays(dias));

                    boolean ok=prestamoDAO.insertar(nuevo);
                    if(ok){
                        // Obtener el ID del préstamo recién creado para la notificación
                        Prestamo creado = prestamoDAO.listarPorUsuario(idUsu).stream().findFirst().orElse(null);
                        if(creado!=null){
                            Libro libro = libroDAO.buscarPorId(idLibro);
                            String tituloLibro = libro!=null?libro.getTitulo():"libro";
                            notifDAO.insertar(creado.getIdPrestamo(), idUsu,
                                usuLogueado.getNombreCompleto()+" solicita: "+tituloLibro);
                            
                            // Enviar notificación por correo al administrador
                            String urlApp = req.getScheme() + "://" + req.getServerName() + 
                                           (req.getServerPort() != 80 && req.getServerPort() != 443 ? ":" + req.getServerPort() : "") +
                                           req.getContextPath();
                            try {
                                EmailUtil.notificarNuevoPrestamo(usuLogueado.getNombreCompleto(), tituloLibro, urlApp);
                            } catch (Exception emailEx) {
                                System.err.println("[PrestamoServlet] Error enviando correo: " + emailEx.getMessage());
                            }
                        }
                        req.setAttribute("exito","Solicitud enviada. Espera la aprobación del bibliotecario.");
                    } else {
                        req.setAttribute("error","No se pudo registrar la solicitud.");
                    }
                    listarYEnviar(req,res,tipo,idUsu);
                    break;

                case "registrarDevolucion":
                    soloAdmin(req,res,tipo); if(res.isCommitted()) return;
                    int idPrest  = parsId(req.getParameter("idPrestamo"));
                    int idLibroD = parsId(req.getParameter("idLibro"));
                    String fecha = v(req.getParameter("fechaDevolucion"));
                    if(fecha.isEmpty()) fecha=LocalDate.now().toString();
                    prestamoDAO.registrarDevolucion(idPrest,fecha);
                    libroDAO.actualizarDisponibilidad(idLibroD,true);
                    req.setAttribute("exito","Devolución registrada correctamente.");
                    listarYEnviar(req,res,tipo,usuLogueado.getIdUsuario());
                    break;

                default:
                    res.sendRedirect(req.getContextPath()+"/prestamo");
            }
        } catch(SQLException e){ error500(req,res,e); }
    }

    private void listarYEnviar(HttpServletRequest req, HttpServletResponse res, String tipo, int idUsu)
            throws SQLException, ServletException, IOException {
        if("ADMIN".equals(tipo)){
            req.setAttribute("prestamos", prestamoDAO.listarTodos());
            req.setAttribute("pendientes", prestamoDAO.listarPendientes());
            req.setAttribute("notificaciones", notifDAO.listarNoLeidas());
        } else if("DOCENTE".equals(tipo)){
            req.setAttribute("prestamos", prestamoDAO.listarDeEstudiantes());
        } else {
            // ESTUDIANTE: solo los suyos
            req.setAttribute("prestamos", prestamoDAO.listarPorUsuario(idUsu));
        }
        reenviar(req,res,"/WEB-INF/vistas/prestamoListado.jsp");
    }

    private void soloAdmin(HttpServletRequest req, HttpServletResponse res, String tipo)
            throws IOException, ServletException {
        if(!"ADMIN".equals(tipo)){
            req.setAttribute("error","Solo el administrador puede realizar esta acción.");
            try{ req.getRequestDispatcher("/WEB-INF/vistas/prestamoListado.jsp").forward(req,res); }catch(Exception ignored){}
        }
    }

    private void reenviar(HttpServletRequest req, HttpServletResponse res, String v) throws ServletException, IOException {
        req.getRequestDispatcher(v).forward(req,res);
    }
    private void error500(HttpServletRequest req, HttpServletResponse res, SQLException e) throws ServletException, IOException {
        req.setAttribute("mensajeError",e.getMessage());
        req.getRequestDispatcher("/WEB-INF/vistas/error500.jsp").forward(req,res);
    }
    private String v(String s){ return s!=null?s.trim():""; }
    private int parsId(String s){ try{ return Integer.parseInt(s); }catch(Exception e){ return -1; } }
}
