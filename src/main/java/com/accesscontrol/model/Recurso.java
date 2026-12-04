package com.accesscontrol.model;

import java.time.LocalDateTime;

/**
 * Representa un equipo o recurso tecnológico en el sistema de inventario de AccessControlIESTP.
 * POJO con campos alineados a la tabla dbo.recurso y métodos de negocio para control de existencias.
 */
public class Recurso {

    private int id;
    private String codigo;
    private String nombre;
    private String descripcion;
    private String categoria;
    private int stock;
    private boolean estado;
    private LocalDateTime fechaCreacion;
    private LocalDateTime fechaActualizacion;

    public Recurso() {
        this.id = 0;
        this.codigo = "";
        this.nombre = "";
        this.descripcion = "";
        this.categoria = "GENERAL";
        this.stock = 0;
        this.estado = true;
    }

    public Recurso(int id, String codigo, String nombre, String descripcion, String categoria,
                   int stock, boolean estado, LocalDateTime fechaCreacion, LocalDateTime fechaActualizacion) {
        this.id = id;
        this.codigo = codigo;
        this.nombre = nombre;
        this.descripcion = descripcion;
        this.categoria = categoria;
        this.stock = stock;
        this.estado = estado;
        this.fechaCreacion = fechaCreacion;
        this.fechaActualizacion = fechaActualizacion;
    }

    public boolean isNuevo() {
        return id == 0;
    }

    /** Un recurso está agotado si el stock disponible es menor o igual a 0. */
    public boolean isAgotado() {
        return stock <= 0;
    }

    /** Retorna una clave descriptiva del estado de existencias para estilos y badges en las vistas. */
    public String getNivelStock() {
        if (isAgotado()) {
            return "AGOTADO";
        }
        return "DISPONIBLE";
    }

    // Getters y Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo != null ? codigo.trim() : "";
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre != null ? nombre.trim() : "";
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion != null ? descripcion.trim() : "";
    }

    public String getCategoria() {
        return categoria;
    }

    public void setCategoria(String categoria) {
        this.categoria = categoria != null ? categoria.trim() : "GENERAL";
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public boolean isEstado() {
        return estado;
    }

    public void setEstado(boolean estado) {
        this.estado = estado;
    }

    public LocalDateTime getFechaCreacion() {
        return fechaCreacion;
    }

    public void setFechaCreacion(LocalDateTime fechaCreacion) {
        this.fechaCreacion = fechaCreacion;
    }

    public LocalDateTime getFechaActualizacion() {
        return fechaActualizacion;
    }

    public void setFechaActualizacion(LocalDateTime fechaActualizacion) {
        this.fechaActualizacion = fechaActualizacion;
    }
}