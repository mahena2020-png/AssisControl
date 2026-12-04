package com.accesscontrol.controller;

import com.accesscontrol.dao.RecursoDAO;
import com.accesscontrol.model.Recurso;
import com.accesscontrol.model.ResumenRecursos;
import com.accesscontrol.util.Flash;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Controlador para la gestión de equipos y recursos tecnológicos en AccessControlIESTP.
 * Patrón Post/Redirect/Get:
 * - GET: Consulta datos y visualiza la interfaz con métricas y tabla DataTables.
 * - POST: Procesa registro, modificación y baja lógica con validación en servidor.
 */
@WebServlet(name = "recursoServlet", value = "/equipos")
public class RecursoServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(RecursoServlet.class.getName());
    private final RecursoDAO recursoDAO = new RecursoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            mostrarLista(request, response, new Recurso(), false);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error al consultar los equipos y recursos en AccessControlIESTP", e);
            Flash.error(request, "No se pudo cargar la información de los equipos.");
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        try {
            if ("guardar".equals(accion)) {
                guardar(request, response);
            } else if ("eliminar".equals(accion)) {
                eliminar(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/equipos");
            }
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error al procesar la operación del equipo", e);
            Flash.error(request, "Ocurrió un error en la base de datos al guardar los datos.");
            response.sendRedirect(request.getContextPath() + "/equipos");
        }
    }

    private void mostrarLista(HttpServletRequest request, HttpServletResponse response,
                              Recurso recurso, boolean abrirModal)
            throws SQLException, ServletException, IOException {

        String buscar = request.getParameter("buscar");
        List<Recurso> recursos = recursoDAO.listar(buscar);
        ResumenRecursos resumen = recursoDAO.obtenerResumenRecursos();

        request.setAttribute("recursos", recursos);
        request.setAttribute("resumen", resumen);
        request.setAttribute("recurso", recurso);
        request.setAttribute("abrirModal", abrirModal);
        request.setAttribute("buscar", buscar != null ? buscar.trim() : "");

        request.getRequestDispatcher("/WEB-INF/views/equipos/lista.jsp").forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        int id = parseEntero(request.getParameter("id"), 0);

        Recurso r = new Recurso();
        r.setId(id);
        r.setCodigo(limpiarTexto(request.getParameter("codigo")));
        r.setNombre(limpiarTexto(request.getParameter("nombre")));
        r.setDescripcion(limpiarTexto(request.getParameter("descripcion")));
        r.setCategoria(limpiarTexto(request.getParameter("categoria")));

        int stock = parseEntero(request.getParameter("stock"), -1);
        r.setStock(stock >= 0 ? stock : 0);

        String error = validar(r, request.getParameter("stock"));

        if (error != null) {
            Flash.error(request, error);
            mostrarLista(request, response, r, true);
            return;
        }

        if (id == 0) {
            recursoDAO.insertar(r);
            Flash.exito(request, "Equipo registrado correctamente en el sistema.");
        } else {
            recursoDAO.actualizar(r);
            Flash.exito(request, "Equipo actualizado correctamente.");
        }

        response.sendRedirect(request.getContextPath() + "/equipos");
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        int id = parseEntero(request.getParameter("id"), 0);
        if (id <= 0) {
            Flash.error(request, "Identificador de equipo inválido.");
        } else {
            recursoDAO.eliminar(id);
            Flash.exito(request, "Equipo desactivado correctamente.");
        }
        response.sendRedirect(request.getContextPath() + "/equipos");
    }

    private String validar(Recurso r, String strStock) throws SQLException {
        if (r.getCodigo().isBlank()) {
            return "El código del equipo es obligatorio.";
        }
        if (r.getCodigo().length() > 50) {
            return "El código no puede superar los 50 caracteres.";
        }
        if (r.getNombre().isBlank()) {
            return "El nombre del equipo es obligatorio.";
        }
        if (r.getNombre().length() > 150) {
            return "El nombre no puede superar los 150 caracteres.";
        }
        if (r.getCategoria().isBlank()) {
            return "La categoría es obligatoria.";
        }
        if (strStock == null || strStock.trim().isEmpty() || r.getStock() < 0) {
            return "La cantidad disponible no puede ser negativa.";
        }
        if (recursoDAO.existeCodigo(r.getCodigo(), r.getId())) {
            return "El código \"" + r.getCodigo() + "\" ya está registrado en otro equipo activo.";
        }
        return null;
    }

    private String limpiarTexto(String texto) {
        return texto == null ? "" : texto.trim();
    }

    private int parseEntero(String texto, int porDefecto) {
        try {
            return (texto == null || texto.isBlank()) ? porDefecto : Integer.parseInt(texto.trim());
        } catch (NumberFormatException e) {
            return porDefecto;
        }
    }
}