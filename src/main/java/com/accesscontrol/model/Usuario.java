package com.accesscontrol.model;

import java.time.LocalDateTime;

/**
 * Representa una fila de la tabla usuario en AccessControlIESTP. Solo datos, sin lógica de negocio.
 * El campo nombreRol viene del JOIN con rol para mostrarlo directamente en las vistas.
 */
public class Usuario {

    private int idUsuario;
    private String nombres;
    private String apellidos;
    private String dni;
    private String email;
    private String usuario;
    private String password;
    private int idRol;
    private String nombreRol;
    private boolean estado;
    private String foto;
    private LocalDateTime fechaRegistro;

    public Usuario() {
    }

    public int getIdUsuario() {
        return idUsuario;
    }

    public void setIdUsuario(int idUsuario) {
        this.idUsuario = idUsuario;
    }

    public String getNombres() {
        return nombres;
    }

    public void setNombres(String nombres) {
        this.nombres = nombres;
    }

    public String getApellidos() {
        return apellidos;
    }

    public void setApellidos(String apellidos) {
        this.apellidos = apellidos;
    }

    public String getDni() {
        return dni;
    }

    public void setDni(String dni) {
        this.dni = dni;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getUsuario() {
        return usuario;
    }

    public void setUsuario(String usuario) {
        this.usuario = usuario;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public int getIdRol() {
        return idRol;
    }

    public void setIdRol(int idRol) {
        this.idRol = idRol;
    }

    public String getNombreRol() {
        return nombreRol;
    }

    public void setNombreRol(String nombreRol) {
        this.nombreRol = nombreRol;
    }

    public boolean isEstado() {
        return estado;
    }

    public void setEstado(boolean estado) {
        this.estado = estado;
    }

    public String getFoto() {
        return foto;
    }

    public void setFoto(String foto) {
        this.foto = foto;
    }

    public LocalDateTime getFechaRegistro() {
        return fechaRegistro;
    }

    public void setFechaRegistro(LocalDateTime fechaRegistro) {
        this.fechaRegistro = fechaRegistro;
    }

    /** Nombres + apellidos juntos, para mostrar en pantalla. */
    public String getNombreCompleto() {
        return (nombres != null ? nombres : "") + " " + (apellidos != null ? apellidos : "");
    }

    /** true si el usuario tiene el rol "Administrador". Lo usan las vistas y los filtros. */
    public boolean isAdministrador() {
        return "Administrador".equalsIgnoreCase(nombreRol);
    }
}