package com.accesscontrol.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class SolicitudDocente {
    private long id;
    private int idUsuario;
    private Integer idMarcacion;
    private String docenteNombre, dni, tipo, horasAfectadas, descripcion, estado, respuesta, archivo;
    private LocalDate fechaIncidencia;
    private LocalDateTime fechaSolicitud;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    public long getId(){return id;} public void setId(long v){id=v;}
    public int getIdUsuario(){return idUsuario;} public void setIdUsuario(int v){idUsuario=v;}
    public Integer getIdMarcacion(){return idMarcacion;} public void setIdMarcacion(Integer v){idMarcacion=v;}
    public String getDocenteNombre(){return docenteNombre;} public void setDocenteNombre(String v){docenteNombre=v;}
    public String getDni(){return dni;} public void setDni(String v){dni=v;}
    public String getTipo(){return tipo;} public void setTipo(String v){tipo=v;}
    public String getTipoNombre(){return switch(tipo==null?"":tipo){case "DESCARGO_TARDANZA"->"Descargo de tardanza o inasistencia";case "COMISION_SERVICIO"->"Comisión de servicio";case "PAPELETA_SALIDA"->"Papeleta de salida";case "LICENCIA_SALUD"->"Licencia por salud / descanso médico";case "OMISION_MARCACION"->"Omisión de marcación en puerta";default->tipo==null?"":tipo;};}
    public String getHorasAfectadas(){return horasAfectadas;} public void setHorasAfectadas(String v){horasAfectadas=v;}
    public String getDescripcion(){return descripcion;} public void setDescripcion(String v){descripcion=v;}
    public String getEstado(){return estado;} public void setEstado(String v){estado=v;}
    public String getRespuesta(){return respuesta;} public void setRespuesta(String v){respuesta=v;}
    public String getArchivo(){return archivo;} public void setArchivo(String v){archivo=v;}
    public LocalDate getFechaIncidencia(){return fechaIncidencia;} public void setFechaIncidencia(LocalDate v){fechaIncidencia=v;}
    public LocalDateTime getFechaSolicitud(){return fechaSolicitud;} public void setFechaSolicitud(LocalDateTime v){fechaSolicitud=v;}
    public String getFechaSolicitudFormateada(){return fechaSolicitud==null?"":fechaSolicitud.format(FMT);}
}
