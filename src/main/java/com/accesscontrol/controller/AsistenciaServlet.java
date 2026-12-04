package com.accesscontrol.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Enlace "Asistencias" del menú. El módulo real (historial + registro) vive en
 * RegistroAccesoServlet (/accesos-detalle), así que aquí solo se redirige.
 */
@WebServlet(name = "asistenciaServlet", value = "/asistencias")
public class AsistenciaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/accesos-detalle");
    }
}
