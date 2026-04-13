package co.biblioteca.uniboyaca.servlet;

import co.biblioteca.uniboyaca.dao.UsuarioDAO;
import co.biblioteca.uniboyaca.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Servlet de auto-registro público.
 * GET  /registro → muestra formulario de registro
 * POST /registro → crea cuenta de ESTUDIANTE o DOCENTE
 */
@WebServlet(name="RegistroServlet", urlPatterns={"/registro"})
public class RegistroServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO;

    @Override
    public void init() throws ServletException { usuarioDAO = new UsuarioDAO(); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String documento  = v(req.getParameter("documento"));
        String nombres    = v(req.getParameter("nombres"));
        String apellidos  = v(req.getParameter("apellidos"));
        String email      = v(req.getParameter("email"));
        String telefono   = v(req.getParameter("telefono"));
        String tipo       = v(req.getParameter("tipoUsuario")); // ESTUDIANTE o DOCENTE
        String password   = v(req.getParameter("password"));
        String password2  = v(req.getParameter("password2"));

        // Validaciones
        if(documento.isEmpty() || nombres.isEmpty() || apellidos.isEmpty() || password.isEmpty()) {
            req.setAttribute("error","Todos los campos obligatorios deben ser llenados.");
            req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req,res); return;
        }
        if(!password.equals(password2)) {
            req.setAttribute("error","Las contraseñas no coinciden.");
            req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req,res); return;
        }
        if(!"ESTUDIANTE".equals(tipo) && !"DOCENTE".equals(tipo)) {
            req.setAttribute("error","Selecciona un tipo de usuario válido.");
            req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req,res); return;
        }

        try {
            Usuario u = new Usuario();
            u.setDocumento(documento);
            u.setNombres(nombres);
            u.setApellidos(apellidos);
            u.setEmail(email);
            u.setTelefono(telefono);
            u.setTipoUsuario(tipo);
            u.setEstado("ACTIVO");
            u.setPassword(password);

            boolean ok = usuarioDAO.insertar(u);
            if(ok) {
                req.getSession(true).setAttribute("exito","¡Cuenta creada! Ya puedes iniciar sesión.");
                res.sendRedirect(req.getContextPath()+"/login");
            } else {
                req.setAttribute("error","No se pudo crear la cuenta. Verifica que el documento no esté registrado.");
                req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req,res);
            }
        } catch(SQLException e) {
            if(e.getMessage()!=null && e.getMessage().contains("Duplicate")) {
                req.setAttribute("error","Ya existe una cuenta con ese documento o email.");
            } else {
                req.setAttribute("error","Error de base de datos: " + e.getMessage());
            }
            req.getRequestDispatcher("/WEB-INF/vistas/registro.jsp").forward(req,res);
        }
    }

    private String v(String s){ return s!=null?s.trim():""; }
}
