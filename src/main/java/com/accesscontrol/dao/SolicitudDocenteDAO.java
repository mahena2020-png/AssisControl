package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.SolicitudDocente;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class SolicitudDocenteDAO {
    public void crear(int usuarioId, String dni, Integer marcacionId, String tipo, LocalDate fecha, String horasAfectadas, String descripcion, String archivo) throws SQLException {
        String sql="INSERT INTO dbo.solicitud_docente(id_usuario,id_marcacion,tipo,fecha_incidencia,horas_afectadas,descripcion,archivo) " +
            "SELECT ?, ?, ?, ?, ?, ?, ? WHERE EXISTS(SELECT 1 FROM dbo.usuario u INNER JOIN dbo.rol r ON r.id_rol=u.id_rol WHERE u.id_usuario=? AND u.estado=1 AND r.nombre='Docente') " +
            "AND (? IS NULL OR EXISTS(SELECT 1 FROM dbo.registro_acceso a WHERE a.id=? AND a.dni_estudiante=? AND a.tipo_persona='DOCENTE'))";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){
            p.setInt(1,usuarioId); if(marcacionId==null)p.setNull(2,Types.INTEGER);else p.setInt(2,marcacionId);
            p.setString(3,tipo);p.setDate(4,java.sql.Date.valueOf(fecha));p.setString(5,horasAfectadas);p.setString(6,descripcion);p.setString(7,archivo);p.setInt(8,usuarioId);
            if(marcacionId==null){p.setNull(9,Types.INTEGER);p.setNull(10,Types.INTEGER);}else{p.setInt(9,marcacionId);p.setInt(10,marcacionId);}p.setString(11,dni);
            if(p.executeUpdate()!=1)throw new SQLException("La cuenta docente o marcación vinculada no está disponible.");
        }
    }

    public List<SolicitudDocente> listar(int usuarioId, boolean admin, String estado) throws SQLException {
        String sql="SELECT TOP(300) s.id_solicitud,s.id_usuario,s.id_marcacion,s.tipo,s.fecha_incidencia,s.horas_afectadas,s.descripcion,s.archivo,s.estado,s.respuesta,s.fecha_solicitud,u.nombres+' '+u.apellidos AS docente,u.dni " +
            "FROM dbo.solicitud_docente s INNER JOIN dbo.usuario u ON u.id_usuario=s.id_usuario WHERE (?=1 OR s.id_usuario=?) AND (?='' OR s.estado=?) " +
            "ORDER BY CASE s.estado WHEN 'PENDIENTE' THEN 0 ELSE 1 END,s.fecha_solicitud DESC";
        List<SolicitudDocente> out=new ArrayList<>();
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){
            p.setInt(1,admin?1:0);p.setInt(2,usuarioId);p.setString(3,estado==null?"":estado);p.setString(4,estado==null?"":estado);
            try(ResultSet r=p.executeQuery()){while(r.next()){SolicitudDocente s=new SolicitudDocente();s.setId(r.getLong("id_solicitud"));s.setIdUsuario(r.getInt("id_usuario"));int m=r.getInt("id_marcacion");if(!r.wasNull())s.setIdMarcacion(m);s.setTipo(r.getString("tipo"));s.setFechaIncidencia(r.getDate("fecha_incidencia").toLocalDate());s.setHorasAfectadas(r.getString("horas_afectadas"));s.setDescripcion(r.getString("descripcion"));s.setArchivo(r.getString("archivo"));s.setEstado(r.getString("estado"));s.setRespuesta(r.getString("respuesta"));s.setDocenteNombre(r.getString("docente"));s.setDni(r.getString("dni"));Timestamp t=r.getTimestamp("fecha_solicitud");if(t!=null)s.setFechaSolicitud(t.toLocalDateTime());out.add(s);}}
        }return out;
    }

    public void resolver(long id,int revisor,String estado,String respuesta)throws SQLException{
        String sql="UPDATE dbo.solicitud_docente SET estado=?,respuesta=?,id_revisor=?,fecha_revision=SYSDATETIME() WHERE id_solicitud=? AND estado='PENDIENTE'";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){p.setString(1,estado);p.setString(2,respuesta);p.setInt(3,revisor);p.setLong(4,id);if(p.executeUpdate()!=1)throw new SQLException("La solicitud ya fue atendida o no existe.");}
    }

    public String obtenerArchivo(long id,int usuarioId,boolean admin)throws SQLException{
        String sql="SELECT archivo FROM dbo.solicitud_docente WHERE id_solicitud=? AND (?=1 OR id_usuario=?)";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){p.setLong(1,id);p.setInt(2,admin?1:0);p.setInt(3,usuarioId);try(ResultSet r=p.executeQuery()){return r.next()?r.getString(1):null;}}
    }
}
