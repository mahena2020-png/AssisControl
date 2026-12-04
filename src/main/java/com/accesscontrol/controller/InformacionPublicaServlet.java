package com.accesscontrol.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/** Páginas públicas con información independiente para cada módulo de AssisControl. */
@WebServlet(name = "informacionPublicaServlet", urlPatterns = "/informacion/*")
public class InformacionPublicaServlet extends HttpServlet {
    private record Modulo(String titulo, String icono, String resumen, String proposito,
                          List<String> funciones, List<String> flujo, String rutaInterna) {}

    private static final Map<String, Modulo> MODULOS = Map.of(
        "panel", new Modulo("Panel de control", "fa-chart-line", "Una vista rápida del estado académico y operativo del instituto.",
            "Reúne indicadores para que dirección y administración identifiquen prioridades sin recorrer cada sección.",
            List.of("Conteo de matrículas vigentes", "Fichas no matriculadas y pendientes de revisión", "Ingresos registrados durante el día", "Acceso directo al padrón y control de entrada"),
            List.of("Inicia sesión con tu cuenta", "Consulta los indicadores disponibles para tu rol", "Abre el módulo que necesita atención"), "/dashboard"),
        "asistencias", new Modulo("Control de ingreso estudiantil", "fa-clipboard-user", "Comprueba la matrícula vigente y el carné antes de registrar asistencia en la entrada del instituto.",
            "El personal autorizado consulta el estado de matrícula, compara la foto del carné con la persona presente y registra el ingreso o salida. Una ficha no matriculada o pendiente no pasa la validación.",
            List.of("Buscar el DNI en el padrón académico", "Distinguir matrícula vigente, no matriculada y pendiente", "Confirmar que la foto del carné coincida con la persona", "Registrar la asistencia solo con matrícula vigente"),
            List.of("Ingresa el DNI", "Revisa el estado de matrícula", "Compara la foto del carné con el estudiante", "Registra solo si figura matriculado vigente y coincide"), "/asistencias"),
        "estudiantes", new Modulo("Padrón y estado de matrícula", "fa-user-graduate", "Consulta quién está matriculado, quién no y qué fichas aún están por verificar.",
            "Mantiene el padrón académico que usa el personal al controlar la entrada. Administración confirma el estado de matrícula; los estados no confirmados no habilitan el registro de ingreso.",
            List.of("Consultar por DNI, código o nombres", "Revisar programa, semestre y turno", "Distinguir matrícula vigente, no matriculada y pendiente", "Confirmar matrícula vigente desde una cuenta administradora"),
            List.of("Busca la ficha académica", "Contrasta el estado con el padrón oficial vigente", "Administración guarda el estado revisado", "El control de ingreso aplica esa validación"), "/estudiantes"),
        "visitantes", new Modulo("Directorio administrativo de personas externas", "fa-address-card", "Consulta de datos básicos para la gestión institucional.",
            "Este directorio no es un control de admisión ni autoriza el ingreso. La entrada de personas externas requiere una decisión independiente del personal responsable.",
            List.of("Consultar los datos registrados de una persona externa", "Mantener DNI y teléfono de contacto", "Revisar si el registro está activo", "No concede ni registra autorización de entrada"),
            List.of("Busca el registro administrativo", "Verifica el motivo con el área responsable", "El personal autorizado decide si permite la visita"), "/visitantes"),
        "equipos", new Modulo("Equipos y recursos", "fa-laptop", "Inventario de equipos tecnológicos y recursos disponibles.",
            "Ayuda a conocer qué recursos tiene el instituto y en qué condición o ubicación se encuentran.",
            List.of("Registrar equipos y características", "Consultar disponibilidad y estado", "Actualizar ubicación o responsable", "Revisar el inventario por tipo"),
            List.of("Ingresa el equipo al inventario", "Actualiza ubicación y estado", "Consulta disponibilidad antes de asignarlo"), "/equipos"),
        "usuarios", new Modulo("Usuarios y permisos", "fa-user-shield", "Gestión de cuentas y niveles de acceso para el personal autorizado.",
            "Cada cuenta accede a las funciones que necesita según su rol y los permisos asignados.",
            List.of("Administrar cuentas del personal", "Asignar roles y permisos", "Habilitar o deshabilitar accesos", "Revisar la información de la cuenta"),
            List.of("El administrador crea o actualiza la cuenta", "Asigna el rol correspondiente", "El usuario ingresa con sus credenciales"), "/usuarios")
    );

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getPathInfo();
        String slug = path == null ? "" : path.replaceFirst("^/", "").replaceFirst("/$", "");
        Modulo modulo = MODULOS.get(slug);
        if (modulo == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("titulo", modulo.titulo());
        request.setAttribute("icono", modulo.icono());
        request.setAttribute("resumen", modulo.resumen());
        request.setAttribute("proposito", modulo.proposito());
        request.setAttribute("funciones", modulo.funciones());
        request.setAttribute("flujo", modulo.flujo());
        request.setAttribute("rutaInterna", modulo.rutaInterna());
        request.getRequestDispatcher("/WEB-INF/views/publico/modulo.jsp").forward(request, response);
    }
}
