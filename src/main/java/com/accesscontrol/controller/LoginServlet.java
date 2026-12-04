package com.accesscontrol.controller;

import com.accesscontrol.dao.UsuarioDAO;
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
import java.util.logging.Level;
import java.util.logging.Logger;

/** Pantalla de inicio de sesión para AccessControlIESTP (ruta pública de acceso al sistema). */
@WebServlet(name = "loginServlet", value = "/login")
public class LoginServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(LoginServlet.class.getName());
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("usuario") != null) {
            Usuario u = (Usuario) session.getAttribute("usuario");
            response.sendRedirect(request.getContextPath() + destinoPorRol(u));
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String usuario = request.getParameter("usuario");
        String clave = request.getParameter("password");

        try {
            Usuario u = (usuario == null || usuario.isBlank()) ? null : usuarioDAO.buscarPorUsuario(usuario.trim());
            if (u != null && Password.verificar(clave == null ? "" : clave, u.getPassword())) {
                if ("Estudiante".equalsIgnoreCase(u.getNombreRol())) {
                    Flash.error(request, "Esta es la entrada del personal. Ingresa desde el Portal del alumno.");
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
                // Se cambia el id de sesión al iniciar sesión para evitar "session fixation"
                request.changeSessionId();
                request.getSession().setAttribute("usuario", u);
                response.sendRedirect(request.getContextPath() + destinoPorRol(u));
                return;
            }
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error consultando el usuario en el login de AccessControlIESTP", e);
            Flash.error(request, "No se pudo validar el usuario. Intenta nuevamente.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Flash.error(request, "Usuario o contraseña incorrectos");
        response.sendRedirect(request.getContextPath() + "/login");
    }

    private String destinoPorRol(Usuario usuario) {
        if ("Estudiante".equalsIgnoreCase(usuario.getNombreRol())) return "/alumnos";
        if ("Docente".equalsIgnoreCase(usuario.getNombreRol())) return "/docente";
        return "/dashboard";
    }
}
