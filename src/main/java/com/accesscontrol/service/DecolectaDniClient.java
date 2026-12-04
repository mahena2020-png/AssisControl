package com.accesscontrol.service;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Cliente servidor-servidor para la consulta de DNI de Decolecta. */
public final class DecolectaDniClient {
    private static final String API_URL = "https://api.decolecta.com/v1/reniec/dni?numero=";
    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5)).build();

    private DecolectaDniClient() { }

    public static DatosPersona consultar(String dni) throws IOException, InterruptedException, ApiException {
        if (dni == null || !dni.matches("\\d{8}")) throw new IllegalArgumentException("DNI inválido.");
        String token = obtenerToken();
        if (token == null || token.isBlank()) throw new ApiException("La consulta de DNI aún no está configurada.");

        HttpRequest solicitud = HttpRequest.newBuilder()
                .uri(URI.create(API_URL + URLEncoder.encode(dni, StandardCharsets.UTF_8)))
                .timeout(Duration.ofSeconds(10)).header("Accept", "application/json")
                .header("Authorization", "Bearer " + token).GET().build();
        HttpResponse<String> respuesta = HTTP.send(solicitud,
                HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        if (respuesta.statusCode() == 404) throw new ApiException("No se encontró información para ese DNI.");
        if (respuesta.statusCode() == 401 || respuesta.statusCode() == 403)
            throw new ApiException("Decolecta rechazó la clave de API configurada.");
        if (respuesta.statusCode() == 429) throw new ApiException("Se alcanzó el límite mensual de consultas de DNI.");
        if (respuesta.statusCode() != 200)
            throw new ApiException("El servicio de consulta no está disponible por el momento.");

        Map<String, String> datos = extraerCampos(respuesta.body());
        String nombres = datos.getOrDefault("first_name", "").trim();
        String paterno = datos.getOrDefault("first_last_name", "").trim();
        String materno = datos.getOrDefault("second_last_name", "").trim();
        String apellidos = (paterno + " " + materno).trim();
        if (nombres.isBlank() || apellidos.isBlank())
            throw new ApiException("La respuesta no contiene nombres y apellidos completos.");
        return new DatosPersona(nombres, apellidos);
    }

    private static String obtenerToken() {
        String token = System.getenv("DECOLECTA_API_KEY");
        if (token == null || token.isBlank()) token = System.getProperty("DECOLECTA_API_KEY");
        if (token != null && !token.isBlank()) return quitarComillas(token.trim());

        String configuracion = System.getenv("DB_ENV_FILE");
        Path[] archivos = configuracion != null && !configuracion.isBlank()
                ? new Path[]{Path.of(configuracion), Path.of(".env.instituto"), Path.of("db.env")}
                : new Path[]{Path.of(".env.instituto"), Path.of("db.env")};
        for (Path archivo : archivos) {
            try {
                if (!Files.isRegularFile(archivo)) continue;
                for (String linea : Files.readAllLines(archivo, StandardCharsets.UTF_8)) {
                    String limpia = linea.trim();
                    if (limpia.startsWith("DECOLECTA_API_KEY="))
                        return quitarComillas(limpia.substring("DECOLECTA_API_KEY=".length()).trim());
                }
            } catch (IOException ignorada) {
                // Se intenta con el siguiente archivo sin registrar datos de configuración.
            }
        }
        return null;
    }

    private static String quitarComillas(String valor) {
        if (valor.length() >= 2 && ((valor.startsWith("'") && valor.endsWith("'"))
                || (valor.startsWith("\"") && valor.endsWith("\""))))
            return valor.substring(1, valor.length() - 1).trim();
        return valor;
    }

    private static Map<String, String> extraerCampos(String json) throws ApiException {
        Map<String, String> campos = new HashMap<>();
        Pattern patron = Pattern.compile("\\\"(first_name|first_last_name|second_last_name)\\\"\\s*:\\s*\\\"((?:\\\\.|[^\\\"\\\\])*)\\\"");
        Matcher matcher = patron.matcher(json == null ? "" : json);
        while (matcher.find()) campos.put(matcher.group(1), decodificarCadenaJson(matcher.group(2)));
        if (campos.isEmpty()) throw new ApiException("No se pudo interpretar la respuesta de Decolecta.");
        return campos;
    }

    private static String decodificarCadenaJson(String valor) {
        StringBuilder resultado = new StringBuilder(valor.length());
        for (int i = 0; i < valor.length(); i++) {
            char actual = valor.charAt(i);
            if (actual != '\\' || i + 1 >= valor.length()) { resultado.append(actual); continue; }
            char escape = valor.charAt(++i);
            switch (escape) {
                case '"' -> resultado.append('"');
                case '\\' -> resultado.append('\\');
                case '/' -> resultado.append('/');
                case 'b' -> resultado.append('\b');
                case 'f' -> resultado.append('\f');
                case 'n' -> resultado.append('\n');
                case 'r' -> resultado.append('\r');
                case 't' -> resultado.append('\t');
                case 'u' -> {
                    if (i + 4 < valor.length()) try {
                        resultado.append((char) Integer.parseInt(valor.substring(i + 1, i + 5), 16)); i += 4;
                    } catch (NumberFormatException ignorada) { resultado.append('u'); }
                }
                default -> resultado.append(escape);
            }
        }
        return resultado.toString();
    }

    public record DatosPersona(String nombres, String apellidos) { }
    public static class ApiException extends Exception {
        public ApiException(String mensaje) { super(mensaje); }
    }
}
