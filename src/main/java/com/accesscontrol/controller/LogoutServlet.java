package com.accesscontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/** Cierra la sesión en AccessControlIESTP. Solo por POST (protegido contra CSRF). */
@WebServlet(name = "logoutServlet", value = "/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        boolean inline = "true".equalsIgnoreCase(request.getHeader("X-Portal-Inline"));
        HttpSession session = request.getSession(false);
        boolean estudiante = false;
        if (session != null) {
            Object actual = session.getAttribute("usuario");
            estudiante = actual instanceof com.accesscontrol.model.Usuario u && "Estudiante".equalsIgnoreCase(u.getNombreRol());
            session.invalidate();
        }
        if (inline) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"ok\":true}");
            return;
        }
        response.sendRedirect(request.getContextPath() + (estudiante ? "/alumnos" : "/login"));
    }
}
