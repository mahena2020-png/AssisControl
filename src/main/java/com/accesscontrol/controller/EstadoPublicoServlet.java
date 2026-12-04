package com.accesscontrol.controller;

import com.accesscontrol.config.Conexion;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/** Estado mínimo y público del servicio; nunca devuelve configuración ni errores internos. */
@WebServlet(name = "estadoPublicoServlet", value = "/estado")
public class EstadoPublicoServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        boolean baseDisponible = false;
        try (Connection connection = Conexion.getConnection();
             PreparedStatement statement = connection.prepareStatement("SELECT 1");
             ResultSet result = statement.executeQuery()) {
            baseDisponible = result.next();
        } catch (SQLException ignored) {
            // El endpoint público informa solo disponibilidad, nunca host, usuario o mensaje SQL.
        }
        if (!baseDisponible) response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        response.getWriter().printf("{\"aplicacion\":\"disponible\",\"baseDatos\":\"%s\"}",
                baseDisponible ? "disponible" : "no_disponible");
    }
}
