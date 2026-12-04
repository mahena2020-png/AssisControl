package com.accesscontrol.controller;

import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.dao.UsuarioDAO.ResultadoCuentaEstudiante;
import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Password;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.text.Normalizer;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Solicita una cuenta de alumno asociada a una ficha activa; queda pendiente de validación institucional. */
@WebServlet(name = "registroEstudianteServlet", value = "/registro-estudiante")
public class RegistroEstudianteServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(RegistroEstudianteServlet.class.getName());
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setAttribute("programa", valor(request.getParameter("programa")));
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuario");
        if (usuario != null) {
            String destino = "Estudiante".equalsIgnoreCase(usuario.getNombreRol()) ? "/mi-cuenta"
                    : "Docente".equalsIgnoreCase(usuario.getNombreRol()) ? "/docente" : "/dashboard";
            response.sendRedirect(request.getContextPath() + destino);
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/registro-estudiante.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        boolean inline = "true".equalsIgnoreCase(request.getHeader("X-Portal-Inline"));
        String dni = valor(request.getParameter("dni"));
        String password = request.getParameter("password");
        String confirmacion = request.getParameter("confirmacion");
        String programa = valor(request.getParameter("programa"));
        request.setAttribute("programa", programa);
        String error = null;
        if (!dni.matches("\\d{8}")) error = "Ingresa un DNI de 8 dígitos.";
        else if (password == null || password.length() < 8) error = "La contraseña debe tener al menos 8 caracteres.";
        else if (!password.equals(confirmacion)) error = "Las contraseñas no coinciden.";

        if (error != null) {
            if (inline) { json(response, HttpServletResponse.SC_BAD_REQUEST, false, error); return; }
            request.setAttribute("error", error);
            request.getRequestDispatcher("/WEB-INF/views/auth/registro-estudiante.jsp").forward(request, response);
            return;
        }

        try {
            if (!programa.isBlank()) {
                Estudiante estudiante = estudianteDAO.obtenerPorDni(dni);
                if (estudiante != null && estudiante.isEstado() && !normalizar(programa).equals(normalizar(estudiante.getCarrera()))) {
                    if (inline) { json(response, 422, false, "El DNI pertenece a otro programa. Verifica tu ficha académica."); return; }
                    request.setAttribute("programaNoCoincide", true);
                    request.getRequestDispatcher("/WEB-INF/views/auth/registro-estudiante.jsp").forward(request, response);
                    return;
                }
            }
            ResultadoCuentaEstudiante resultado = usuarioDAO.solicitarCuentaEstudiante(dni, Password.encriptar(password));
            if (inline) {
                switch (resultado) {
                    case CREADA_PENDIENTE -> json(response, HttpServletResponse.SC_CREATED, true, "Cuenta solicitada. El personal del instituto validará tu ficha antes de habilitar la consulta de asistencias.");
                    case CUENTA_EXISTENTE -> json(response, HttpServletResponse.SC_CONFLICT, false, "Ya existe una cuenta para este DNI. Cambia a “Ya tengo cuenta” para consultar tus asistencias.");
                    case SIN_FICHA_ACTIVA -> json(response, HttpServletResponse.SC_NOT_FOUND, false, "No encontramos una ficha con matrícula vigente para este DNI. Comunícate con Administración para revisar el padrón.");
                }
                return;
            }
            request.setAttribute("solicitudEnviada", resultado == ResultadoCuentaEstudiante.CREADA_PENDIENTE);
            request.setAttribute("cuentaExistente", resultado == ResultadoCuentaEstudiante.CUENTA_EXISTENTE);
            request.setAttribute("sinFichaActiva", resultado == ResultadoCuentaEstudiante.SIN_FICHA_ACTIVA);
            request.getRequestDispatcher("/WEB-INF/views/auth/registro-estudiante.jsp").forward(request, response);
        } catch (SQLException e) {
            LOG.log(Level.WARNING, "No se pudo procesar una solicitud de cuenta de estudiante", e);
            if (inline) { json(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE, false, "No se pudo crear la cuenta ahora. Inténtalo más tarde."); return; }
            request.setAttribute("error", "No se pudo procesar ahora. Inténtalo más tarde o comunícate con administración.");
            request.getRequestDispatcher("/WEB-INF/views/auth/registro-estudiante.jsp").forward(request, response);
        }
    }

    private String valor(String texto) { return texto == null ? "" : texto.trim(); }

    private String normalizar(String texto) {
        return Normalizer.normalize(texto == null ? "" : texto, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "").trim().toLowerCase();
    }

    private void json(HttpServletResponse response, int status, boolean ok, String mensaje) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write("{\"ok\":" + ok + ",\"message\":\"" + escaparJson(mensaje) + "\"}");
    }

    private String escaparJson(String value) {
        return (value == null ? "" : value).replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\r", "\\r").replace("\n", "\\n").replace("\t", "\\t");
    }
}
