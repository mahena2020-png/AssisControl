package com.accesscontrol.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Representa un registro de acceso o asistencia en AccessControlIESTP.
 * Mantiene los datos del estudiante/visitante, tipo de ingreso/salida, usuario registrador y estado.
 */
public class RegistroAcceso {

    private static final DateTimeFormatter FMT_FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");

    private int id;
    private String tipoAcceso;      // INGRESO, SALIDA
    private String tipoPersona;     // ESTUDIANTE, DOCENTE
    private String dniEstudiante;
    private String estudianteNombre; // JOIN opcional con la tabla estudiante / persona
    private String estudianteCodigo; // Código de matrícula del estudiante
    private String estudianteCarrera;// Programa de estudios
    private String observacion;
    private String estado;          // COMPLETADO, ANULADO
    private int idUsuario;
    private String usuarioNombre;   // JOIN opcional con la tabla usuario
    private LocalDateTime fechaRegistro;

    public RegistroAcceso() {}

    // ---- Getters y Setters ------------------------------------------------

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTipoAcceso() { return tipoAcceso; }
    public void setTipoAcceso(String tipoAcceso) { this.tipoAcceso = tipoAcceso; }

    public String getTipoPersona() { return tipoPersona; }
    public void setTipoPersona(String tipoPersona) { this.tipoPersona = tipoPersona; }

    public String getDniEstudiante() { return dniEstudiante; }
    public void setDniEstudiante(String dniEstudiante) { this.dniEstudiante = dniEstudiante; }

    public String getEstudianteNombre() { return estudianteNombre; }
    public void setEstudianteNombre(String estudianteNombre) { this.estudianteNombre = estudianteNombre; }

    public String getEstudianteCodigo() { return estudianteCodigo; }
    public void setEstudianteCodigo(String estudianteCodigo) { this.estudianteCodigo = estudianteCodigo; }

    public String getEstudianteCarrera() { return estudianteCarrera; }
    public void setEstudianteCarrera(String estudianteCarrera) { this.estudianteCarrera = estudianteCarrera; }

    public String getObservacion() { return observacion; }
    public void setObservacion(String observacion) { this.observacion = observacion; }

    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }

    public int getIdUsuario() { return idUsuario; }
    public void setIdUsuario(int idUsuario) { this.idUsuario = idUsuario; }

    public String getUsuarioNombre() { return usuarioNombre; }
    public void setUsuarioNombre(String usuarioNombre) { this.usuarioNombre = usuarioNombre; }

    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(LocalDateTime fechaRegistro) { this.fechaRegistro = fechaRegistro; }

    // ---- Métodos de conveniencia ------------------------------------------

    /** Retorna si este registro de acceso está anulado */
    public boolean isAnulado() {
        return "ANULADO".equalsIgnoreCase(estado);
    }

    /** Retorna la fecha y hora formateada para mostrar en la interfaz */
    public String getFechaFormateada() {
        return fechaRegistro != null ? fechaRegistro.format(FMT_FECHA) : "";
    }

    /** Retorna la hora exacta formateada (HH:mm:ss) */
    public String getHoraFormateada() {
        return fechaRegistro != null ? fechaRegistro.format(DateTimeFormatter.ofPattern("HH:mm:ss")) : "";
    }
}
