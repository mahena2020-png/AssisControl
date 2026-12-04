package com.accesscontrol.filter;

import com.accesscontrol.model.Usuario;
import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.util.Flash;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Guardián de acceso para AccessControlIESTP: intercepta TODA petición ("/*").
 * Valida sesiones activas y limita los módulos a los permisos de cada rol.
 */
@WebFilter("/*")
public class AuthFilter extends HttpFilter {
    private static final Logger LOG=Logger.getLogger(AuthFilter.class.getName());
    private final UsuarioDAO usuarioDAO=new UsuarioDAO();

    @Override
    protected void doFilter(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        String contexto = request.getContextPath();
        String ruta = request.getRequestURI().substring(contexto.length());

        if (ruta.startsWith("/assets/")) {
            // Recursos estáticos: revalidación en cada petición para reflejar cambios instantáneos.
            response.setHeader("Cache-Control", "no-cache");
        } else {
            // Cabeceras anti-caché para páginas privadas y de autenticación.
            response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            response.setHeader("Pragma", "no-cache");
            response.setHeader("Expires", "0");
        }

        if (esRutaPublica(request, ruta)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession();
        Usuario usuarioSesion = (Usuario) session.getAttribute("usuario");
        if (usuarioSesion == null) {
            response.sendRedirect(contexto + "/login");
            return;
        }

        Usuario usuario;
        try {
            usuario=usuarioDAO.buscarActivoPorId(usuarioSesion.getIdUsuario());
        }catch(SQLException e){LOG.log(Level.SEVERE,"No se pudo validar el rol vigente de la sesión",e);response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,"No se pudo validar tu acceso ahora.");return;}
        if(usuario==null){session.invalidate();response.sendRedirect(contexto+"/login");return;}
        session.setAttribute("usuario",usuario);

        String rol = usuario.getNombreRol() == null ? "" : usuario.getNombreRol().trim();
        if ("Estudiante".equalsIgnoreCase(rol)) {
            if (ruta.equals("/dashboard") || ruta.equals("/login")) {
                response.sendRedirect(contexto + "/mi-cuenta");
                return;
            }
            if (!ruta.equals("/mi-cuenta") && !ruta.equals("/carnet-barra") && !ruta.equals("/logout")) {
                Flash.error(request, "Tu cuenta de estudiante solo puede consultar su propio portal.");
                response.sendRedirect(contexto + "/mi-cuenta");
                return;
            }
        } else if (!tieneAcceso(rol, ruta)) {
            Flash.error(request, "Este módulo no está habilitado para tu rol.");
            response.sendRedirect(contexto + inicioPorRol(rol));
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean esRutaPublica(HttpServletRequest request, String ruta) {
        if (ruta.equals("/solicitudes-matricula")) {
            String accion=request.getParameter("accion");
            if ("admin".equals(accion) || "archivo".equals(accion) || "resolver".equals(accion)) return false;
        }
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.equals("/login") || ruta.equals("/alumnos") || ruta.equals("/registro-estudiante") || ruta.equals("/solicitudes-matricula") || ruta.equals("/consulta-dni")
                || ruta.equals("/estado") || ruta.startsWith("/assets/") || ruta.startsWith("/informacion/") || ruta.startsWith("/pagina/");
    }

    private boolean tieneAcceso(String rol, String ruta) {
        if ("Administrador".equalsIgnoreCase(rol)) return true;
        if (ruta.equals("/logout") || ruta.equals("/perfil")) return true;
        if ("Vigilante".equalsIgnoreCase(rol)) {
            return ruta.equals("/dashboard") || ruta.equals("/accesos-detalle")
                    || ruta.equals("/asistencias") || ruta.equals("/accesos") || ruta.equals("/asistencia")
                    || ruta.equals("/personas") || ruta.equals("/visitantes");
        }
        if ("Docente".equalsIgnoreCase(rol)) return ruta.equals("/docente") || ruta.equals("/solicitudes-docente");
        // Docentes consultan su historial personal; no ven el padrón ni operan el control de puerta.
        return false;
    }

    private String inicioPorRol(String rol) {
        if ("Estudiante".equalsIgnoreCase(rol)) return "mi-cuenta";
        if ("Administrador".equalsIgnoreCase(rol) || "Vigilante".equalsIgnoreCase(rol)) return "dashboard";
        if ("Docente".equalsIgnoreCase(rol)) return "docente";
        return "perfil";
    }
}
