package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.dao.UsuarioDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.RegistroAcceso;
import com.accesscontrol.model.ResumenAccesos;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Flash;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Controlador del módulo de Historial y Terminal de Accesos / Asistencias para AccessControlIESTP.
 *
 * GET  /accesos-detalle            → Historial de ingresos + KPI del día
 * GET  /accesos-detalle?accion=nuevo → Vista para registro manual de acceso
 * POST /accesos-detalle accion=registrar → Registra un nuevo ingreso/salida por DNI o Código
 * POST /accesos-detalle accion=anular    → Anula o rectifica un registro de acceso
 * GET  /accesos-detalle?accion=buscarEstudiante&q=xxx → API JSON para búsqueda en vivo por DNI o Nombres (AJAX)
 */
@WebServlet(name = "RegistroAccesoServlet", value = "/accesos-detalle")
public class RegistroAccesoServlet extends HttpServlet {

    // LÍNEA CORREGIDA: Usar RegistroAccesoServlet.class en lugar de VentasServlet.class
    private static final Logger LOG = Logger.getLogger(RegistroAccesoServlet.class.getName());
    private final RegistroAccesoDAO accesoDAO = new RegistroAccesoDAO();
    private final EstudianteDAO estudianteDAO = new EstudianteDAO();
    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    // -------------------------------------------------------------------------
    // GET
    // -------------------------------------------------------------------------

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");

        if ("nuevo".equals(accion)) {
            mostrarFormularioNuevo(request, response);
        } else if ("buscarEstudiante".equals(accion)) {
            buscarEstudianteJson(request, response);
        } else if ("buscarPorDni".equals(accion)) {
            buscarEstudiantePorDni(request, response);
        } else if ("buscarDocentePorDni".equals(accion)) {
            buscarDocentePorDni(request, response);
        } else if ("buscarPorCodigoBarras".equals(accion)) {
            buscarEstudiantePorCodigoBarras(request, response);
        } else {
            mostrarHistorial(request, response);
        }
    }

    // -------------------------------------------------------------------------
    // POST
    // -------------------------------------------------------------------------

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String accion = request.getParameter("accion");
        try {
            if ("registrar".equals(accion)) {
                registrarAcceso(request, response);
            } else if ("anular".equals(accion)) {
                anularAcceso(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/accesos-detalle");
            }
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error al procesar operación de acceso institucional", e);
            Flash.error(request, "Error en la base de datos: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/accesos-detalle");
        }
    }

    // -------------------------------------------------------------------------
    // Vistas
    // -------------------------------------------------------------------------

    /** Muestra el historial de accesos con los KPI del día. */
    private void mostrarHistorial(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String buscar = request.getParameter("buscar");
            String estado = request.getParameter("estado");

            List<RegistroAcceso> accesos = accesoDAO.listar(buscar, estado);
            ResumenAccesos resumen = accesoDAO.obtenerResumenDia();

            request.setAttribute("accesos", accesos);
            request.setAttribute("resumen", resumen);
            request.setAttribute("buscar", buscar != null ? buscar.trim() : "");
            request.setAttribute("filtroEstado", estado != null ? estado : "");

            request.getRequestDispatcher("/WEB-INF/views/accesos/index.jsp")
                    .forward(request, response);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error al cargar historial de accesos", e);
            Flash.error(request, "No se pudo cargar el historial de asistencias.");
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    /** Muestra la interfaz para registrar un acceso manual en el instituto. */
    private void mostrarFormularioNuevo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Estudiante> estudiantes = estudianteDAO.listar(null, 1, 100);
            request.setAttribute("estudiantes", estudiantes);
            request.getRequestDispatcher("/WEB-INF/views/accesos/nuevo.jsp")
                    .forward(request, response);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "Error al cargar el formulario de accesos", e);
            Flash.error(request, "No se pudo cargar el directorio de estudiantes.");
            response.sendRedirect(request.getContextPath() + "/accesos-detalle");
        }
    }

    // -------------------------------------------------------------------------
    // API JSON interna (AJAX)
    // -------------------------------------------------------------------------

    /** Devuelve un JSON con los estudiantes que coinciden con el DNI o nombre buscado. */
    private void buscarEstudianteJson(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String q = request.getParameter("q");
        response.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            List<Estudiante> lista = estudianteDAO.listar(q, 1, 20);
            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < lista.size(); i++) {
                Estudiante e = lista.get(i);
                if (i > 0) json.append(",");
                json.append("{")
                        .append("\"id\":").append(e.getIdEstudiante()).append(",")
                        .append("\"codigo\":\"").append(escapar(e.getCodigo())).append("\",")
                        .append("\"nombre\":\"").append(escapar(e.getNombre())).append("\",")
                        .append("\"apellido\":\"").append(escapar(e.getApellido())).append("\",")
                        .append("\"dni\":\"").append(escapar(e.getDni())).append("\",")
                        .append("\"carrera\":\"").append(escapar(e.getCarrera())).append("\"")
                        .append("}");
            }
            json.append("]");
            out.print(json);
        } catch (SQLException e) {
            LOG.log(Level.WARNING, "Error en búsqueda AJAX de estudiantes", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().print("{\"error\":\"Error al buscar estudiantes\"}");
        }
    }

    /** Recupera únicamente la ficha del DNI exacto desde la base local del instituto. */
    private void buscarEstudiantePorDni(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        String dni = limpiar(request.getParameter("dni"));
        response.setHeader("Cache-Control", "no-store");
        if (!dni.matches("\\d{8}")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"Ingresa los 8 dígitos del DNI.\"}");
            return;
        }
        try (PrintWriter out = response.getWriter()) {
            Estudiante e = estudianteDAO.obtenerPorDni(dni);
            if (e == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.print("{\"encontrado\":false,\"matriculado\":false,\"mensaje\":\"No hay una ficha activa con ese DNI. No se autoriza el ingreso; deriva el caso a Administración.\"}");
                return;
            }
            out.print("{\"encontrado\":true,\"matriculado\":" + "MATRICULADO".equals(e.getEstadoMatricula()) +
                    ",\"estadoMatricula\":\"" + escapar(e.getEstadoMatricula()) +
                    "\",\"mensaje\":\"" + ("MATRICULADO".equals(e.getEstadoMatricula()) ? "Matrícula vigente." : "La ficha existe, pero la matrícula no está confirmada como vigente. No autorices la entrada; deriva el caso a Administración.") +
                    "\",\"dni\":\"" + escapar(e.getDni()) +
                    "\",\"codigo\":\"" + escapar(e.getCodigo()) +
                    "\",\"nombre\":\"" + escapar(e.getNombre()) +
                    "\",\"apellido\":\"" + escapar(e.getApellido()) +
                    "\",\"programa\":\"" + escapar(e.getCarrera()) + "\"}");
        } catch (SQLException e) {
            LOG.log(Level.WARNING, "Error en búsqueda exacta por DNI", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"No se pudo consultar el padrón.\"}");
        }
    }

    private void buscarDocentePorDni(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");response.setHeader("Cache-Control","no-store");
        String dni=limpiar(request.getParameter("dni"));
        if(!dni.matches("\\d{8}")){response.setStatus(HttpServletResponse.SC_BAD_REQUEST);response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"Ingresa los 8 dígitos del DNI.\"}");return;}
        try {
            Usuario docente=usuarioDAO.buscarDocenteActivoPorDni(dni);
            if(docente==null){response.setStatus(HttpServletResponse.SC_NOT_FOUND);response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"No hay una cuenta docente activa en el padrón de personal. No registres el movimiento; deriva el caso a Administración.\"}");return;}
            response.getWriter().print("{\"encontrado\":true,\"autorizado\":true,\"dni\":\""+escapar(docente.getDni())+"\",\"nombre\":\""+escapar(docente.getNombres())+"\",\"apellido\":\""+escapar(docente.getApellidos())+"\"}");
        }catch(SQLException e){LOG.log(Level.WARNING,"Error buscando docente activo",e);response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"No se pudo consultar el padrón de personal.\"}");}
    }

    /** Valida el identificador aleatorio del carné, sin exponer ni codificar el DNI en barras. */
    private void buscarEstudiantePorCodigoBarras(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        String codigo = limpiar(request.getParameter("codigo"));
        if (!codigo.matches("(?i)[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"El código leído no tiene un formato válido.\"}");
            return;
        }
        try {
            String canonico = java.util.UUID.fromString(codigo).toString();
            Estudiante e = estudianteDAO.obtenerPorCodigoCarnet(canonico);
            if (e == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().print("{\"encontrado\":false,\"matriculado\":false,\"mensaje\":\"Código no reconocido o ficha inactiva. No autorices el ingreso; deriva el caso a Administración.\"}");
                return;
            }
            boolean matriculado = "MATRICULADO".equals(e.getEstadoMatricula());
            response.getWriter().print("{\"encontrado\":true,\"matriculado\":" + matriculado +
                    ",\"codigoCarnet\":\"" + escapar(canonico) + "\",\"dni\":\"" + escapar(e.getDni()) +
                    "\",\"codigo\":\"" + escapar(e.getCodigo()) + "\",\"nombre\":\"" + escapar(e.getNombre()) +
                    "\",\"apellido\":\"" + escapar(e.getApellido()) + "\",\"programa\":\"" + escapar(e.getCarrera()) +
                    "\",\"mensaje\":\"" + (matriculado ? "Matrícula vigente." : "La ficha no tiene matrícula vigente. No autorices el ingreso; deriva el caso a Administración.") + "\"}");
        } catch (IllegalArgumentException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"El código leído no tiene un formato válido.\"}");
        } catch (SQLException e) {
            LOG.log(Level.WARNING, "Error validando código de carné", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"No se pudo consultar el padrón.\"}");
        }
    }

    // -------------------------------------------------------------------------
    // Operaciones de negocio
    // -------------------------------------------------------------------------

    private void registrarAcceso(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        Usuario usuario = (Usuario) request.getSession().getAttribute("usuario");
        int idUsuario = (usuario != null) ? usuario.getIdUsuario() : 0;

        String tipoAcceso = limpiar(request.getParameter("tipoAcceso")).toUpperCase(java.util.Locale.ROOT);
        String tipoPersona=limpiar(request.getParameter("tipoPersona")).toUpperCase(java.util.Locale.ROOT);
        String dniEstudiante = limpiar(request.getParameter("dniEstudiante"));
        String codigoCarnet = limpiar(request.getParameter("codigoCarnet"));
        String observacion = limpiar(request.getParameter("observacion"));
        boolean identidadConfirmada = "on".equalsIgnoreCase(limpiar(request.getParameter("identidadConfirmada")));

        if (!"INGRESO".equals(tipoAcceso) && !"SALIDA".equals(tipoAcceso)) {
            Flash.error(request, "Movimiento inválido. Selecciona ingreso o salida.");
            response.sendRedirect(request.getContextPath() + "/accesos-detalle?accion=nuevo");
            return;
        }

        if (dniEstudiante.isBlank()) {
            Flash.error(request, "Debes ingresar o escanear el DNI del estudiante.");
            response.sendRedirect(request.getContextPath() + "/accesos-detalle?accion=nuevo");
            return;
        }
        if (!dniEstudiante.matches("\\d{8}")) {
            Flash.error(request, "El DNI debe tener exactamente 8 dígitos.");
            response.sendRedirect(request.getContextPath() + "/accesos-detalle?accion=nuevo");
            return;
        }
        if (!identidadConfirmada) {
            Flash.error(request, "No se registró el movimiento. Primero confirma que el carné coincide con la persona presente.");
            response.sendRedirect(request.getContextPath() + "/accesos-detalle?accion=nuevo");
            return;
        }
        if (!List.of("ESTUDIANTE","DOCENTE").contains(tipoPersona)) {
            Flash.error(request,"Selecciona si el movimiento corresponde a estudiante o docente.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return;
        }

        Estudiante estudiante=null; Usuario docente=null;
        if("ESTUDIANTE".equals(tipoPersona)) {
            if (!codigoCarnet.isBlank()) {
                if (!codigoCarnet.matches("(?i)[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")) {
                    Flash.error(request,"El código del carné no es válido. Vuelve a escanearlo.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return;
                }
                estudiante=estudianteDAO.obtenerPorCodigoCarnet(java.util.UUID.fromString(codigoCarnet).toString());
                if (estudiante != null && !dniEstudiante.equals(estudiante.getDni())) estudiante = null;
            } else {
                estudiante=estudianteDAO.obtenerPorDni(dniEstudiante);
            }
            if(estudiante==null){Flash.error(request,"INGRESO NO AUTORIZADO: no hay una ficha activa para ese DNI. No se registró el movimiento; deriva el caso a Administración.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return;}
            if(!"MATRICULADO".equals(estudiante.getEstadoMatricula())){Flash.error(request,"INGRESO NO AUTORIZADO: la matrícula figura como "+estudiante.getEstadoMatricula().replace('_',' ')+". No se registró el movimiento; Administración debe confirmar el padrón vigente.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return;}
        } else {
            if (!codigoCarnet.isBlank()) { Flash.error(request,"El carné digital de estudiante no se puede usar para registrar personal docente.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return; }
            docente=usuarioDAO.buscarDocenteActivoPorDni(dniEstudiante);
            if(docente==null){Flash.error(request,"INGRESO NO AUTORIZADO: el DNI no corresponde a un docente activo. No se registró el movimiento; deriva el caso a Administración.");response.sendRedirect(request.getContextPath()+"/accesos-detalle?accion=nuevo");return;}
        }

        RegistroAcceso acceso = new RegistroAcceso();
        acceso.setTipoAcceso(tipoAcceso.isBlank() ? "INGRESO" : tipoAcceso);
        acceso.setDniEstudiante(dniEstudiante);
        acceso.setObservacion(observacion.isBlank() ? null : observacion);
        acceso.setIdUsuario(idUsuario);

        acceso.setTipoPersona(tipoPersona);
        if("DOCENTE".equals(tipoPersona)) accesoDAO.registrarDocente(acceso); else accesoDAO.registrar(acceso);
        String sujeto=docente!=null?" al docente "+docente.getNombres()+" "+docente.getApellidos():" al estudiante "+estudiante.getNombre()+" "+estudiante.getApellido();
        Flash.exito(request, ("INGRESO".equals(tipoAcceso) ? "Ingreso validado y registrado" : "Salida registrada") + sujeto + ".");
        response.sendRedirect(request.getContextPath() + "/accesos-detalle");
    }

    private void anularAcceso(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        int id = parseEntero(request.getParameter("id"), 0);
        if (id <= 0) {
            Flash.error(request, "Identificador de acceso inválido.");
        } else {
            accesoDAO.anular(id);
            Flash.exito(request, "Registro de acceso anulado correctamente.");
        }
        response.sendRedirect(request.getContextPath() + "/accesos-detalle");
    }

    // -------------------------------------------------------------------------
    // Utilidades
    // -------------------------------------------------------------------------

    private String limpiar(String s) {
        return s == null ? "" : s.trim();
    }

    private int parseEntero(String s, int def) {
        try { return (s == null || s.isBlank()) ? def : Integer.parseInt(s.trim()); }
        catch (NumberFormatException e) { return def; }
    }

    private String escapar(String s) {
        if (s == null) return "";
        StringBuilder json = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\' -> json.append("\\\\");
                case '"' -> json.append("\\\"");
                case '\n' -> json.append("\\n");
                case '\r' -> json.append("\\r");
                case '\t' -> json.append("\\t");
                default -> {
                    if (c < 0x20) json.append(String.format("\\u%04x", (int) c));
                    else json.append(c);
                }
            }
        }
        return json.toString();
    }
}
