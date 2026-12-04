package com.accesscontrol.controller;

import com.accesscontrol.dao.PersonaDAO;
import com.accesscontrol.model.Persona;
import com.accesscontrol.util.Flash;
import com.accesscontrol.util.ValidacionNombre;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * CRUD de Personas / Visitantes para AccessControlIESTP.
 * Mismo patrón: GET solo muestra, POST solo modifica,
 * crear/editar ocurre en un modal dentro de lista.jsp.
 */
@WebServlet(name = "personaServlet", value = {"/personas", "/visitantes"})
public class PersonaServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(PersonaServlet.class.getName());
    // Paginado amplio en el servidor para permitir filtrado client-side con DataTables
    private static final int POR_PAGINA = 5000;

    private final PersonaDAO personaDAO = new PersonaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            mostrarLista(request, response, new Persona(), false);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error consultando personas en AccessControlIESTP", e);
            Flash.error(request, "No se pudo cargar la información de personas.");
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
                response.sendRedirect(request.getContextPath() + "/personas");
            }
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error guardando la persona", e);
            Flash.error(request, "Ocurrió un error al guardar los datos.");
            response.sendRedirect(request.getContextPath() + "/personas");
        }
    }

    private void mostrarLista(HttpServletRequest request, HttpServletResponse response, Persona persona,
                              boolean abrirModal) throws SQLException, ServletException, IOException {
        String buscar = request.getParameter("buscar");
        int pagina = Math.max(parseEntero(request.getParameter("pagina"), 1), 1);

        int total = personaDAO.contar(buscar);
        int totalPaginas = Math.max((int) Math.ceil(total / (double) POR_PAGINA), 1);
        pagina = Math.min(pagina, totalPaginas);

        request.setAttribute("personas", personaDAO.listar(buscar, pagina, POR_PAGINA));
        request.setAttribute("buscar", buscar == null ? "" : buscar);
        request.setAttribute("pagina", pagina);
        request.setAttribute("totalPaginas", totalPaginas);
        request.setAttribute("persona", persona);
        request.setAttribute("abrirModal", abrirModal);
        request.getRequestDispatcher("/WEB-INF/views/personas/lista.jsp").forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        int id = parseEntero(request.getParameter("idPersona"), 0);

        Persona p = new Persona();
        p.setIdPersona(id);
        p.setNombre(valor(request.getParameter("nombre")));
        p.setApellido(valor(request.getParameter("apellido")));
        p.setDni(valor(request.getParameter("dni")));
        p.setTelefono(valor(request.getParameter("telefono")));

        String error = validar(p);
        if (error != null) {
            Flash.error(request, error);
            mostrarLista(request, response, p, true);
            return;
        }

        if (id == 0) {
            personaDAO.insertar(p);
            Flash.exito(request, "Persona registrada correctamente.");
        } else {
            personaDAO.actualizar(p);
            Flash.exito(request, "Persona actualizada correctamente.");
        }
        response.sendRedirect(request.getContextPath() + "/personas");
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseEntero(request.getParameter("id"), 0);
        personaDAO.eliminar(id);
        Flash.exito(request, "Persona eliminada correctamente.");
        response.sendRedirect(request.getContextPath() + "/personas");
    }

    private String validar(Persona p) throws SQLException {
        if (p.getNombre().isBlank() || p.getApellido().isBlank() || p.getDni().isBlank()
                || p.getTelefono().isBlank()) {
            return "Todos los campos son obligatorios.";
        }
        if (!p.getDni().matches("\\d{8}")) {
            return "El DNI debe tener exactamente 8 dígitos.";
        }
        if (!ValidacionNombre.esValido(p.getNombre()) || !ValidacionNombre.esValido(p.getApellido())) {
            return "Nombre y apellido solo admiten letras, tildes, espacios, guiones y apóstrofes.";
        }
        if (personaDAO.existeDni(p.getDni(), p.getIdPersona())) {
            return "Ya existe otra persona registrada con ese número de DNI.";
        }
        return null;
    }

    private String valor(String texto) {
        return texto == null ? "" : texto.trim();
    }

    private int parseEntero(String texto, int porDefecto) {
        try {
            return texto == null ? porDefecto : Integer.parseInt(texto.trim());
        } catch (NumberFormatException e) {
            return porDefecto;
        }
    }
}
