package com.accesscontrol.util;

import java.util.regex.Pattern;

/** Reglas compartidas para nombres y apellidos de personas. */
public final class ValidacionNombre {

    private static final Pattern NOMBRE = Pattern.compile(
            "[\\p{L}][\\p{L}\\p{M}]*(?:[ '\\u2019-][\\p{L}][\\p{L}\\p{M}]*)*");

    private ValidacionNombre() { }

    public static boolean esValido(String valor) {
        if (valor == null) return false;
        String limpio = valor.trim();
        return !limpio.isEmpty() && limpio.length() <= 100 && NOMBRE.matcher(limpio).matches();
    }
}
