package com.accesscontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Set;

/** Sirve cada sección de la web institucional como una página independiente. */
@WebServlet(name = "paginaPublicaServlet", urlPatterns = "/pagina/*")
public class PaginaPublicaServlet extends HttpServlet {
    private static final Set<String> PAGINAS = Set.of("inicio", "nosotros", "programas", "contacto", "manual", "justificacion");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getPathInfo();
        String pagina = path == null ? "inicio" : path.replaceFirst("^/", "").replaceFirst("/$", "");
        if (!PAGINAS.contains(pagina)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("pagina", pagina);
        request.getRequestDispatcher("/WEB-INF/views/publico/pagina.jsp").forward(request, response);
    }
}
