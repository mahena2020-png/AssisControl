package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.model.ResumenAccesos;
import com.accesscontrol.model.ResumenRecursos;
import com.accesscontrol.util.Flash;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.Collections;

/** Panel de control principal (Dashboard) para AccessControlIESTP. */
@WebServlet(name = "dashboardServlet", value = "/dashboard")
public class DashboardServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(DashboardServlet.class.getName());
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();
    private final RegistroAccesoDAO accesoDAO = new RegistroAccesoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            // Métricas principales para las tarjetas del Dashboard institucional
            request.setAttribute("totalEstudiantes", estudianteDAO.contarEstudiantes());
            request.setAttribute("matriculadosVigentes", estudianteDAO.contarPorEstadoMatricula("MATRICULADO"));
            request.setAttribute("noMatriculados", estudianteDAO.contarPorEstadoMatricula("NO_MATRICULADO"));
            request.setAttribute("matriculasPendientes", estudianteDAO.contarPorEstadoMatricula("PENDIENTE"));
            request.setAttribute("totalUsuarios", usuarioDAO.contarActivos());
            request.setAttribute("resumen", accesoDAO.obtenerResumenDiaEstudiantes());
            request.setAttribute("resumenRecursos", new com.accesscontrol.dao.RecursoDAO().obtenerResumenRecursos());
            request.setAttribute("accesosRecientes", accesoDAO.listarRecientes(6));
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error cargando los totales del dashboard de AccessControlIESTP", e);
            Flash.error(request, "No se pudieron cargar los datos del dashboard. Revisa la conexión a SQL Server.");
            request.setAttribute("totalEstudiantes", 0);
            request.setAttribute("matriculadosVigentes", 0);
            request.setAttribute("noMatriculados", 0);
            request.setAttribute("matriculasPendientes", 0);
            request.setAttribute("totalUsuarios", 0);
            request.setAttribute("resumen", new ResumenAccesos());
            request.setAttribute("resumenRecursos", new ResumenRecursos());
            request.setAttribute("accesosRecientes", Collections.emptyList());
        }
        request.getRequestDispatcher("/WEB-INF/views/dashboard/index.jsp").forward(request, response);
    }
}
