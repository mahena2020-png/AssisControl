package com.accesscontrol.controller;

import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.model.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Consulta privada de las marcaciones del docente autenticado. */
@WebServlet(name="docentePortalServlet", value="/docente")
public class DocentePortalServlet extends HttpServlet {
    private static final Logger LOG=Logger.getLogger(DocentePortalServlet.class.getName());
    private final RegistroAccesoDAO accesoDAO=new RegistroAccesoDAO();

    @Override protected void doGet(HttpServletRequest request,HttpServletResponse response)throws ServletException,IOException {
        Usuario usuario=(Usuario)request.getSession().getAttribute("usuario");
        if(usuario==null||!"Docente".equalsIgnoreCase(usuario.getNombreRol())){response.sendRedirect(request.getContextPath()+"/dashboard");return;}
        response.sendRedirect(request.getContextPath()+"/solicitudes-docente?vista=asistencia");
    }
}
