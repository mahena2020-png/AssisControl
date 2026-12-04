package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.RegistroAcceso;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Password;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Portal privado del alumno: obtiene el DNI solo de la sesión autenticada. */
@WebServlet(name = "miCuentaEstudianteServlet", value = "/mi-cuenta")
public class MiCuentaEstudianteServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(MiCuentaEstudianteServlet.class.getName());
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final RegistroAccesoDAO accesoDAO = new RegistroAccesoDAO();
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuario");
        if (usuario == null || !"Estudiante".equalsIgnoreCase(usuario.getNombreRol())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        try {
            Estudiante estudiante = estudianteDAO.obtenerPorDni(usuario.getDni());
            if (estudiante == null) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "No se encontró una ficha estudiantil activa asociada a esta cuenta.");
                return;
            }
            List<RegistroAcceso> marcaciones = accesoDAO.listarPorDni(usuario.getDni());
            request.setAttribute("estudiante", estudiante);
            request.setAttribute("marcaciones", marcaciones);
            request.setAttribute("resumen", accesoDAO.obtenerResumenPorDni(usuario.getDni()));
            request.getRequestDispatcher("/WEB-INF/views/estudiante/mi-cuenta.jsp").forward(request, response);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "No se pudo cargar el resumen privado del estudiante", e);
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo cargar tu información ahora.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuario");
        if (usuario == null || !"Estudiante".equalsIgnoreCase(usuario.getNombreRol())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        String actual = request.getParameter("passwordActual");
        String nueva = request.getParameter("passwordNueva");
        try {
            Usuario deBase = usuarioDAO.obtenerPorId(usuario.getIdUsuario());
            if (deBase == null || actual == null || !Password.verificar(actual, deBase.getPassword())) {
                request.getSession().setAttribute("mensajeCuenta", "La contraseña actual no es correcta.");
            } else if (nueva == null || nueva.length() < 8 || !nueva.equals(request.getParameter("confirmarPassword"))) {
                request.getSession().setAttribute("mensajeCuenta", "Revisa que la nueva contraseña tenga 8 caracteres y ambas coincidan.");
            } else {
                usuarioDAO.cambiarPassword(usuario.getIdUsuario(), Password.encriptar(nueva));
                request.getSession().setAttribute("mensajeCuenta", "Tu contraseña se actualizó correctamente.");
            }
        } catch (SQLException e) {
            LOG.log(Level.WARNING, "No se pudo actualizar la contraseña de estudiante", e);
            request.getSession().setAttribute("mensajeCuenta", "No se pudo actualizar la contraseña ahora.");
        }
        response.sendRedirect(request.getContextPath() + "/mi-cuenta");
    }
}
