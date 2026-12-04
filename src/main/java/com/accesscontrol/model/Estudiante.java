package com.accesscontrol.model;

import java.time.LocalDateTime;

/** Representa una fila de la tabla estudiante en AccessControlIESTP. Solo datos, sin lógica de negocio. */
public class Estudiante {

    private int idEstudiante;
    private String codigo;
    private String codigoCarnet;
    private String nombre;
    private String apellido;
    private String dni;
    private String carrera;
    private String semestre;
    private String turno;
    private boolean estado;
    private String estadoMatricula = "PENDIENTE";
    private LocalDateTime fechaRegistro;

    public Estudiante() {
    }

    public int getIdEstudiante() {
        return idEstudiante;
    }

    public void setIdEstudiante(int idEstudiante) {
        this.idEstudiante = idEstudiante;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public String getCodigoCarnet() { return codigoCarnet; }
    public void setCodigoCarnet(String codigoCarnet) { this.codigoCarnet = codigoCarnet; }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getApellido() {
        return apellido;
    }

    public void setApellido(String apellido) {
        this.apellido = apellido;
    }

    public String getDni() {
        return dni;
    }

    public void setDni(String dni) {
        this.dni = dni;
    }

    public String getCarrera() {
        return carrera;
    }

    public void setCarrera(String carrera) {
        this.carrera = carrera;
    }

    public String getSemestre() {
        return semestre;
    }

    public void setSemestre(String semestre) {
        this.semestre = semestre;
    }

    public String getTurno() {
        return turno;
    }

    public void setTurno(String turno) {
        this.turno = turno;
    }

    public boolean isEstado() {
        return estado;
    }

    public void setEstado(boolean estado) {
        this.estado = estado;
    }

    public String getEstadoMatricula() { return estadoMatricula; }

    public void setEstadoMatricula(String estadoMatricula) {
        this.estadoMatricula = estadoMatricula == null ? "PENDIENTE" : estadoMatricula;
    }

    public LocalDateTime getFechaRegistro() {
        return fechaRegistro;
    }

    public void setFechaRegistro(LocalDateTime fechaRegistro) {
        this.fechaRegistro = fechaRegistro;
    }

    /** Nombre + apellido juntos, para mostrar en pantallas y reportes. */
    public String getNombreCompleto() {
        return (nombre != null ? nombre : "") + " " + (apellido != null ? apellido : "");
    }
}
