package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Flash;
import com.accesscontrol.util.ValidacionNombre;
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
 * CRUD de Estudiantes para AccessControlIESTP.
 * GET solo muestra listados/filtros, POST maneja acciones de guardar y eliminar,
 * con soporte para modales dentro de lista.jsp.
 */
@WebServlet(name = "estudianteServlet", value = "/estudiantes")
public class EstudianteServlet extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(EstudianteServlet.class.getName());
    private static final int POR_PAGINA = 5000;
    private static final List<String> PROGRAMAS_ESTUDIO = List.of(
            "Asistencia Administrativa",
            "Diseño y Programación Web",
            "Electricidad Industrial",
            "Electrónica Industrial",
            "Mantenimiento de Maquinaria Pesada",
            "Mecatrónica Automotriz",
            "Mecánica de Producción Industrial",
            "Metalurgia",
            "Tecnología de Análisis Químico");

    private final EstudianteDAO estudianteDAO = new EstudianteDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            mostrarLista(request, response, new Estudiante(), false);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error consultando estudiantes en AccessControlIESTP", e);
            Flash.error(request, "No se pudo cargar la información de estudiantes.");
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
            } else if ("actualizarMatricula".equals(accion)) {
                actualizarMatricula(request, response);
            } else if ("eliminar".equals(accion)) {
                eliminar(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/estudiantes");
            }
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error guardando el estudiante", e);
            Flash.error(request, "Ocurrió un error al guardar los datos del estudiante.");
            response.sendRedirect(request.getContextPath() + "/estudiantes");
        }
    }

    private void mostrarLista(HttpServletRequest request, HttpServletResponse response, Estudiante estudiante,
                              boolean abrirModal) throws SQLException, ServletException, IOException {
        String buscar = request.getParameter("buscar");
        int pagina = Math.max(parseEntero(request.getParameter("pagina"), 1), 1);

        int total = estudianteDAO.contar(buscar);
        int totalPaginas = Math.max((int) Math.ceil(total / (double) POR_PAGINA), 1);
        pagina = Math.min(pagina, totalPaginas);

        request.setAttribute("estudiantes", estudianteDAO.listar(buscar, pagina, POR_PAGINA));
        request.setAttribute("buscar", buscar == null ? "" : buscar);
        request.setAttribute("pagina", pagina);
        request.setAttribute("totalPaginas", totalPaginas);
        request.setAttribute("estudiante", estudiante);
        request.setAttribute("programasEstudio", PROGRAMAS_ESTUDIO);
        request.setAttribute("abrirModal", abrirModal);
        request.getRequestDispatcher("/WEB-INF/views/estudiante/lista.jsp").forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        int id = parseEntero(request.getParameter("idEstudiante"), 0);

        Estudiante e = new Estudiante();
        e.setIdEstudiante(id);
        e.setCodigo(valor(request.getParameter("codigo")));
        e.setNombre(valor(request.getParameter("nombre")));
        e.setApellido(valor(request.getParameter("apellido")));
        e.setDni(valor(request.getParameter("dni")));
        e.setCarrera(valor(request.getParameter("carrera")));
        e.setSemestre(valor(request.getParameter("semestre")));
        e.setTurno(valor(request.getParameter("turno")));

        Estudiante existente = id == 0 ? null : estudianteDAO.obtenerPorId(id);
        String error = validar(e, existente);
        if (error != null) {
            Flash.error(request, error);
            mostrarLista(request, response, e, true);
            return;
        }

        if (id == 0) {
            estudianteDAO.insertar(e);
            Flash.exito(request, "Estudiante registrado correctamente.");
        } else {
            estudianteDAO.actualizar(e);
            Flash.exito(request, "Estudiante actualizado correctamente.");
        }
        response.sendRedirect(request.getContextPath() + "/estudiantes");
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseEntero(request.getParameter("id"), 0);
        estudianteDAO.eliminar(id);
        Flash.exito(request, "Estudiante eliminado correctamente.");
        response.sendRedirect(request.getContextPath() + "/estudiantes");
    }

    private void actualizarMatricula(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuario");
        if (usuario == null || !usuario.isAdministrador()) {
            Flash.error(request, "Solo Administración puede confirmar el estado de matrícula.");
            response.sendRedirect(request.getContextPath() + "/estudiantes");
            return;
        }
        int id = parseEntero(request.getParameter("idEstudiante"), 0);
        String estado = valor(request.getParameter("estadoMatricula")).toUpperCase(java.util.Locale.ROOT);
        if (id <= 0 || !List.of("MATRICULADO", "NO_MATRICULADO", "PENDIENTE").contains(estado)) {
            Flash.error(request, "Selecciona un estado de matrícula válido.");
            response.sendRedirect(request.getContextPath() + "/estudiantes");
            return;
        }
        estudianteDAO.actualizarEstadoMatricula(id, estado);
        Flash.exito(request, "Estado de matrícula actualizado: " + estado.replace('_', ' ') + ".");
        response.sendRedirect(request.getContextPath() + "/estudiantes");
    }

    private String validar(Estudiante e, Estudiante existente) throws SQLException {
        if (e.getCodigo().isBlank() || e.getNombre().isBlank() || e.getApellido().isBlank()
                || e.getDni().isBlank() || e.getCarrera().isBlank() || e.getSemestre().isBlank() || e.getTurno().isBlank()) {
            return "Todos los campos institucionales son obligatorios.";
        }
        if (!e.getDni().matches("\\d{8}")) {
            return "El DNI del estudiante debe tener exactamente 8 dígitos.";
        }
        if (!ValidacionNombre.esValido(e.getNombre()) || !ValidacionNombre.esValido(e.getApellido())) {
            return "Nombres y apellidos solo admiten letras, tildes, espacios, guiones y apóstrofes.";
        }
        boolean programaVigente = PROGRAMAS_ESTUDIO.contains(e.getCarrera());
        boolean conservaProgramaAnterior = existente != null && e.getCarrera().equals(existente.getCarrera());
        if (!programaVigente && !conservaProgramaAnterior) {
            return "Selecciona uno de los programas de estudio vigentes del instituto.";
        }
        if (estudianteDAO.existeDni(e.getDni(), e.getIdEstudiante())) {
            return "Ya existe otro estudiante registrado con ese número de DNI.";
        }
        return null;
    }

    private String valor(String texto) {
        return texto == null ? "" : texto.trim();
    }

    private int parseEntero(String texto, int porDefecto) {
        try {
            return texto == null ? porDefecto : Integer.parseInt(texto.trim());
        } catch (NumberFormatException exception) {
            return porDefecto;
        }
    }
}
