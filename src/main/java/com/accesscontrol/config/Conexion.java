package com.accesscontrol.config;

import com.microsoft.sqlserver.jdbc.SQLServerDataSource;

import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.net.InetAddress;

/**
 * Punto único de acceso a la base de datos para AccessControlIESTP.
 *
 * Mantiene un pool de conexiones reutilizables para optimizar el rendimiento.
 * Utiliza variables de entorno (DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD)
 * con valores por defecto orientados a SQL Server local o contenedores Docker.
 */
public class Conexion {

    private static final java.util.logging.Logger LOG = java.util.logging.Logger.getLogger(Conexion.class.getName());

    // Valores opcionales leídos de un archivo de configuración. Se usa "db.env" (NO ".env", que es
    // el de Docker y apunta a host.docker.internal). Se busca en la carpeta desde donde se lanzó
    // Tomcat/IntelliJ, o en la ruta indicada por la variable de entorno DB_ENV_FILE.
    private static final java.util.Map<String, String> ENV_MAP = new java.util.HashMap<>();
    static {
        String rutaEnv = System.getenv("DB_ENV_FILE");
        java.nio.file.Path envPath = java.nio.file.Paths.get(rutaEnv != null && !rutaEnv.isBlank() ? rutaEnv : "db.env");
        if (java.nio.file.Files.exists(envPath)) {
            try (java.io.BufferedReader reader = java.nio.file.Files.newBufferedReader(envPath)) {
                String line;
                while ((line = reader.readLine()) != null) {
                    line = line.trim();
                    if (line.isEmpty() || line.startsWith("#")) continue;
                    int idx = line.indexOf('=');
                    if (idx > 0) {
                        String key = line.substring(0, idx).trim();
                        String value = line.substring(idx + 1).trim();
                        ENV_MAP.put(key, value);
                    }
                }
            } catch (Exception e) {
                LOG.log(java.util.logging.Level.WARNING, "Error loading .env file for DB config", e);
            }
        }
    }

    private static final String HOST = resolveHost();
    private static final int PORT = Integer.parseInt(getEnv("DB_PORT", "1433"));
    private static final String DATABASE = getEnv("DB_NAME", "DB_AssisControl");
    // Login creado por database/DB_AssisControl.sql: funciona en cualquier PC donde se haya corrido el script.
    private static final String USER = getEnv("DB_USER", "plantilla_app");
    private static final String PASSWORD = getEnv("DB_PASSWORD", "Plantilla#2025");

    private static String resolveHost() {
        String valor = getEnv("DB_HOST", "localhost");
        try {
            InetAddress.getByName(valor);
            return valor;
        } catch (Exception e) {
            LOG.log(java.util.logging.Level.WARNING,
                    "Host DB '" + valor + "' no resolvible, usando localhost", e);
            return "localhost";
        }
    }

    private static String getEnv(String nombre, String porDefecto) {
        // First check the loaded .env map, then system environment variables
        String valor = ENV_MAP.get(nombre);
        if (valor == null || valor.isBlank()) {
            valor = System.getenv(nombre);
        }
        return (valor == null || valor.isBlank()) ? porDefecto : valor;
    }

    private static final int TAMANO_POOL = 10;
    private static final BlockingQueue<Connection> pool = new ArrayBlockingQueue<>(TAMANO_POOL);
    private static final java.util.concurrent.atomic.AtomicInteger creadas = new java.util.concurrent.atomic.AtomicInteger();

    private Conexion() {
        // Clase de utilidad: no se instancia
    }

    /**
     * Toma una conexión libre del pool. Al cerrarla (try-with-resources) vuelve al pool, no se destruye.
     * Las conexiones se crean recién cuando se necesitan: si SQL Server no está disponible al arrancar,
     * la aplicación igual levanta y muestra el error, y vuelve a funcionar en cuanto la BD responde.
     */
    public static Connection getConnection() throws SQLException {
        try {
            Connection real = pool.poll();
            if (real == null) {
                if (creadas.incrementAndGet() <= TAMANO_POOL) {
                    try {
                        real = crearConexionReal();
                    } catch (SQLException e) {
                        creadas.decrementAndGet();
                        LOG.log(java.util.logging.Level.SEVERE,
                                "No se pudo conectar a " + HOST + ":" + PORT + "/" + DATABASE + " con usuario " + USER, e);
                        throw e;
                    }
                } else {
                    creadas.decrementAndGet();
                    real = pool.take();
                }
            }
            if (!real.isValid(2)) {
                // La conexión se cayó (ej. se reinició SQL Server): se reemplaza por una nueva.
                try { real.close(); } catch (SQLException ignorada) { }
                try {
                    real = crearConexionReal();
                } catch (SQLException e) {
                    creadas.decrementAndGet();
                    throw e;
                }
            }
            return envolver(real);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new SQLException("Interrumpido esperando una conexión libre del pool", e);
        }
    }

    private static Connection crearConexionReal() throws SQLException {
        SQLServerDataSource dataSource = new SQLServerDataSource();
        dataSource.setServerName(HOST);
        dataSource.setPortNumber(PORT);
        dataSource.setDatabaseName(DATABASE);
        dataSource.setUser(USER);
        dataSource.setPassword(PASSWORD);
        dataSource.setEncrypt("true");
        dataSource.setTrustServerCertificate(true);
        return dataSource.getConnection();
    }

    /** Envuelve la conexión real: intercepta close() para devolverla al pool en vez de cerrarla. */
    private static Connection envolver(Connection real) {
        InvocationHandler manejador = new InvocationHandler() {
            @Override
            public Object invoke(Object proxy, Method metodo, Object[] argumentos) throws Throwable {
                if ("close".equals(metodo.getName())) {
                    pool.put(real);
                    return null;
                }
                try {
                    return metodo.invoke(real, argumentos);
                } catch (InvocationTargetException e) {
                    throw e.getCause();
                }
            }
        };
        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(), new Class<?>[] { Connection.class }, manejador);
    }
}