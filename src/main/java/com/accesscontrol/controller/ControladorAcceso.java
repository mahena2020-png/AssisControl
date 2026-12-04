package com.accesscontrol.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Ruta /asistencia ("Marcar ingreso / salida"): redirige al formulario de registro de
 * RegistroAccesoServlet, que es quien valida el DNI y guarda en la base de datos.
 */
@WebServlet(name = "controladorAcceso", value = "/asistencia")
public class ControladorAcceso extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/accesos-detalle?accion=nuevo");
    }
}
