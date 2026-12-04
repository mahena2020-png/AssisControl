package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.RegistroAcceso;
import com.accesscontrol.model.ResumenAccesos;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Flash;
import com.accesscontrol.util.Password;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Entrada de estudiantes, separada del acceso del personal. */
@WebServlet(name = "portalAlumnoServlet", value = "/alumnos")
public class PortalAlumnoServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(PortalAlumnoServlet.class.getName());
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final RegistroAccesoDAO accesoDAO = new RegistroAccesoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        boolean inline = "true".equalsIgnoreCase(request.getHeader("X-Portal-Inline")) || "true".equals(request.getParameter("inline"));
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("usuario") instanceof Usuario usuario) {
            if ("Estudiante".equalsIgnoreCase(usuario.getNombreRol())) {
                if (inline) { responderAsistencia(response, usuario); return; }
                response.sendRedirect(request.getContextPath() + "/mi-cuenta");
            } else {
                if (inline) { json(response, HttpServletResponse.SC_FORBIDDEN, "Esta consulta es solo para la cuenta de un alumno."); return; }
                response.sendRedirect(request.getContextPath() + ("Docente".equalsIgnoreCase(usuario.getNombreRol()) ? "/docente" : "/dashboard"));
            }
            return;
        }
        if (inline) { json(response, HttpServletResponse.SC_UNAUTHORIZED, "Inicia sesión para consultar tus asistencias."); return; }
        request.setAttribute("programa", request.getParameter("programa"));
        HttpSession flash = request.getSession(false);
        if (flash != null) {
            request.setAttribute("flashTipo", flash.getAttribute("flashTipo"));
            request.setAttribute("flashMsg", flash.getAttribute("flashMsg"));
            flash.removeAttribute("flashTipo");
            flash.removeAttribute("flashMsg");
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/portal-alumno.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        boolean inline = "true".equalsIgnoreCase(request.getHeader("X-Portal-Inline"));
        String dni = request.getParameter("dni") == null ? "" : request.getParameter("dni").trim();
        String password = request.getParameter("password") == null ? "" : request.getParameter("password");
        String programa = request.getParameter("programa") == null ? "" : request.getParameter("programa").trim();
        try {
            Usuario usuario = dni.matches("\\d{8}") ? usuarioDAO.buscarPorUsuario(dni) : null;
            if (usuario == null || !"Estudiante".equalsIgnoreCase(usuario.getNombreRol())
                    || !Password.verificar(password, usuario.getPassword())) {
                if (inline) { json(response, HttpServletResponse.SC_UNAUTHORIZED, "No pudimos validar la cuenta. Revisa tu DNI y contraseña."); return; }
                Flash.error(request, "No se pudo validar la cuenta. Revisa tu DNI y contraseña o solicita ayuda en Contacto.");
                response.sendRedirect(url(request, programa));
                return;
            }
            Estudiante estudiante = estudianteDAO.obtenerPorDni(dni);
            if (estudiante == null || !programa.isBlank() && !normalizar(programa).equals(normalizar(estudiante.getCarrera()))) {
                if (inline) { json(response, 422, "El DNI no coincide con el programa seleccionado. Revisa tu ficha académica."); return; }
                Flash.error(request, "El DNI no figura en el programa seleccionado. Verifica el programa o ingresa desde el portal general.");
                response.sendRedirect(url(request, programa));
                return;
            }
            request.changeSessionId();
            request.getSession().setAttribute("usuario", usuario);
            if (inline) { responderAsistencia(response, usuario); return; }
            response.sendRedirect(request.getContextPath() + "/mi-cuenta");
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "No se pudo validar la cuenta del portal estudiantil", e);
            if (inline) { json(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo consultar el padrón ahora. Inténtalo nuevamente."); return; }
            Flash.error(request, "No se pudo consultar el padrón. Intenta nuevamente en unos minutos.");
            response.sendRedirect(url(request, programa));
        }
    }

    private String url(HttpServletRequest request, String programa) {
        String base = request.getContextPath() + "/alumnos";
        return programa.isBlank() ? base : base + "?programa=" + java.net.URLEncoder.encode(programa, java.nio.charset.StandardCharsets.UTF_8);
    }

    private String normalizar(String value) {
        if (value == null) return "";
        return Normalizer.normalize(value, Normalizer.Form.NFD).replaceAll("\\p{M}", "").trim().toLowerCase();
    }

    private void responderAsistencia(HttpServletResponse response, Usuario usuario) throws IOException {
        try {
            Estudiante estudiante = estudianteDAO.obtenerPorDni(usuario.getDni());
            if (estudiante == null || !estudiante.isEstado()) {
                json(response, HttpServletResponse.SC_FORBIDDEN, "No encontramos una ficha activa vinculada a esta cuenta.");
                return;
            }
            ResumenAccesos resumen = accesoDAO.obtenerResumenPorDni(usuario.getDni());
            List<RegistroAcceso> marcaciones = accesoDAO.listarPorDni(usuario.getDni());
            StringBuilder out = new StringBuilder("{\"ok\":true,\"estudiante\":{\"nombre\":\"")
                    .append(escaparJson(estudiante.getNombreCompleto().trim())).append("\",\"programa\":\"")
                    .append(escaparJson(estudiante.getCarrera())).append("\",\"codigo\":\"")
                    .append(escaparJson(estudiante.getCodigo())).append("\",\"semestre\":\"")
                    .append(escaparJson(estudiante.getSemestre())).append("\",\"turno\":\"")
                    .append(escaparJson(estudiante.getTurno())).append("\"},\"resumen\":{\"totalAccesos\":")
                    .append(resumen.getTotalAccesos()).append(",\"totalIngresos\":").append(resumen.getTotalIngresos())
                    .append(",\"totalSalidas\":").append(resumen.getTotalSalidas()).append("},\"marcaciones\":[");
            for (int i = 0; i < marcaciones.size(); i++) {
                RegistroAcceso m = marcaciones.get(i);
                if (i > 0) out.append(',');
                out.append("{\"fecha\":\"").append(escaparJson(m.getFechaFormateada()))
                        .append("\",\"tipo\":\"").append(escaparJson(m.getTipoAcceso()))
                        .append("\",\"estado\":\"").append(escaparJson(m.getEstado())).append("\"}");
            }
            out.append("]}");
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.setHeader("Cache-Control", "no-store");
            response.getWriter().write(out.toString());
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "No se pudieron cargar las asistencias en el portal público del alumno", e);
            json(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudieron cargar tus asistencias. Inténtalo más tarde.");
        }
    }

    private void json(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write("{\"ok\":false,\"message\":\"" + escaparJson(message) + "\"}");
    }

    private String escaparJson(String value) {
        return (value == null ? "" : value).replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\r", "\\r").replace("\n", "\\n").replace("\t", "\\t");
    }
}
