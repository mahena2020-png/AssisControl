package com.accesscontrol.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Encripta y verifica contraseñas con BCrypt para AccessControlIESTP.
 * Nunca se guarda ni se compara una contraseña en texto plano: siempre se trabaja con su hash.
 */
public class Password {

    private Password() {
        // Clase de utilidad: no se instancia
    }

    /** Genera el hash seguro que se guarda en la base de datos. */
    public static String encriptar(String clave) {
        return BCrypt.hashpw(clave, BCrypt.gensalt());
    }

    /** Compara una clave en texto plano contra el hash guardado. */
    public static boolean verificar(String clave, String hash) {
        return BCrypt.checkpw(clave, hash);
    }

    /** Utilidad de consola: imprime el hash de "admin123" para pegarlo en el script SQL inicial. */
    public static void main(String[] args) {
        System.out.println(encriptar("admin123"));
    }
}