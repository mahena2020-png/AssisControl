package com.accesscontrol.controller;

import com.accesscontrol.service.DecolectaDniClient;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Consulta de nombres por DNI. La credencial de Decolecta permanece en el servidor. */
@WebServlet(name = "consultaDniServlet", value = "/consulta-dni")
public class ConsultaDniServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(ConsultaDniServlet.class.getName());
    private static final int MAX_CONSULTAS = 30;
    private static final long VENTANA_MS = 60_000L;
    private static final ConcurrentHashMap<String, Contador> CONSULTAS = new ConcurrentHashMap<>();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        if (!permitido(request.getRemoteAddr())) {
            response.setStatus(429);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"Se alcanzó el límite temporal de consultas. Inténtalo en un minuto.\"}");
            return;
        }
        String dni = request.getParameter("dni");
        if (dni == null || !dni.matches("\\d{8}")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"Ingresa los 8 dígitos del DNI.\"}");
            return;
        }
        try {
            DecolectaDniClient.DatosPersona persona = DecolectaDniClient.consultar(dni);
            response.getWriter().print("{\"encontrado\":true,\"nombre\":\"" + escapar(persona.nombres())
                    + "\",\"apellido\":\"" + escapar(persona.apellidos()) + "\"}");
        } catch (DecolectaDniClient.ApiException e) {
            response.setStatus(HttpServletResponse.SC_BAD_GATEWAY);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"" + escapar(e.getMessage()) + "\"}");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"La consulta fue interrumpida. Inténtalo nuevamente.\"}");
        } catch (IOException e) {
            LOG.log(Level.WARNING, "No se pudo contactar el servicio de consulta DNI de Decolecta", e);
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            response.getWriter().print("{\"encontrado\":false,\"mensaje\":\"No se pudo conectar con el servicio de consulta. Puedes escribir los datos manualmente.\"}");
        }
    }

    private static boolean permitido(String ip) {
        long ahora = System.currentTimeMillis();
        Contador contador = CONSULTAS.compute(ip == null ? "desconocido" : ip, (clave, actual) -> {
            if (actual == null || ahora - actual.inicio > VENTANA_MS) return new Contador(ahora, new AtomicInteger(1));
            actual.cantidad.incrementAndGet();
            return actual;
        });
        if (CONSULTAS.size() > 2048) CONSULTAS.entrySet().removeIf(e -> ahora - e.getValue().inicio > VENTANA_MS);
        return contador.cantidad.get() <= MAX_CONSULTAS;
    }

    private static String escapar(String valor) {
        if (valor == null) return "";
        return valor.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\r", "\\r").replace("\n", "\\n").replace("\t", "\\t");
    }

    private record Contador(long inicio, AtomicInteger cantidad) { }
}
