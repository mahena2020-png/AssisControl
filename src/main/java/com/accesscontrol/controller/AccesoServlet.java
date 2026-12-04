package com.accesscontrol.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/** Ruta corta /accesos: redirige al historial de accesos (RegistroAccesoServlet). */
@WebServlet(name = "accesoServlet", value = "/accesos")
public class AccesoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/accesos-detalle");
    }
}
