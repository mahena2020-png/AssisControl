package com.accesscontrol.filter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * Protección anti-CSRF para AccessControlIESTP: cada sesión maneja un token aleatorio ("csrf")
 * que se valida obligatoriamente en cada petición POST para evitar falsificación de solicitudes.
 */
@WebFilter("/*")
public class CsrfFilter extends HttpFilter {

    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    protected void doFilter(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        String contexto = request.getContextPath();
        String ruta = request.getRequestURI().substring(contexto.length());
        if (ruta.startsWith("/assets/")) {
            // Los recursos estáticos no llevan formulario ni sesión.
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession();
        String token = (String) session.getAttribute("csrf");
        if (token == null) {
            token = generarToken();
            session.setAttribute("csrf", token);
        }

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String tokenRecibido;
            if (request.getContentType() != null && request.getContentType().toLowerCase().startsWith("multipart/form-data")) {
                try (InputStream input = request.getPart("_csrf").getInputStream()) {
                    tokenRecibido = new String(input.readNBytes(256), StandardCharsets.UTF_8).trim();
                }
            } else {
                tokenRecibido = request.getParameter("_csrf");
            }
            if (tokenRecibido == null || !tokenRecibido.equals(token)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Token CSRF inválido o ausente en la petición");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    private String generarToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
