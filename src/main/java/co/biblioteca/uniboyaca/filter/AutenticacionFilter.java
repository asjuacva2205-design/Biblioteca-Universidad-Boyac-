package co.biblioteca.uniboyaca.filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;

/**
 * Filtro de autenticacion — protege todas las rutas del sistema.
 * Si no hay sesion activa, redirige al login.
 */
@WebFilter(urlPatterns = {"/prestamo", "/multa", "/usuario", "/autor", "/categoria", "/editorial", "/dashboard"})
public class AutenticacionFilter implements Filter {

    @Override
    public void init(FilterConfig fc) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest  req = (HttpServletRequest)  request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session  = req.getSession(false);
        boolean     logueado = (session != null && session.getAttribute("usuarioLogueado") != null);

        if (logueado) {
            chain.doFilter(request, response);
        } else {
            res.sendRedirect(req.getContextPath() + "/login");
        }
    }

    @Override
    public void destroy() {}
}
