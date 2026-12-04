package com.accesscontrol.model;

import java.time.LocalDateTime;

/**
 * Representa el detalle o información extendida de un registro de acceso en AccessControlIESTP.
 */
public class DetalleAcceso {

    private int id;
    private int idRegistroAcceso;
    private String dniEstudiante;
    private String estudianteNombre;
    private String estudianteCarrera;
    private String tipoAcceso;
    private LocalDateTime fechaRegistro;
    private String observacion;

    public DetalleAcceso() {}

    // ---- Getters y Setters ------------------------------------------------

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getIdRegistroAcceso() { return idRegistroAcceso; }
    public void setIdRegistroAcceso(int idRegistroAcceso) { this.idRegistroAcceso = idRegistroAcceso; }

    public String getDniEstudiante() { return dniEstudiante; }
    public void setDniEstudiante(String dniEstudiante) { this.dniEstudiante = dniEstudiante; }

    public String getEstudianteNombre() { return estudianteNombre; }
    public void setEstudianteNombre(String estudianteNombre) { this.estudianteNombre = estudianteNombre; }

    public String getEstudianteCarrera() { return estudianteCarrera; }
    public void setEstudianteCarrera(String estudianteCarrera) { this.estudianteCarrera = estudianteCarrera; }

    public String getTipoAcceso() { return tipoAcceso; }
    public void setTipoAcceso(String tipoAcceso) { this.tipoAcceso = tipoAcceso; }

    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(LocalDateTime fechaRegistro) { this.fechaRegistro = fechaRegistro; }

    public String getObservacion() { return observacion; }
    public void setObservacion(String observacion) { this.observacion = observacion; }
}