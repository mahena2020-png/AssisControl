package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.SolicitudMatricula;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SolicitudMatriculaDAO {
    public void crear(SolicitudMatricula s, String frente, String reverso, String carne, String constancia) throws SQLException {
        String sql = "INSERT INTO dbo.solicitud_matricula(codigo_seguimiento,dni,nombre,apellido,programa,correo,telefono,documento_dni_frente,documento_dni_reverso,documento_carne,documento_constancia) VALUES(?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection c = Conexion.getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1,s.getCodigo()); p.setString(2,s.getDni()); p.setString(3,s.getNombre()); p.setString(4,s.getApellido());
            p.setString(5,s.getPrograma()); p.setString(6,s.getCorreo()); p.setString(7,s.getTelefono());
            p.setString(8,frente); p.setString(9,reverso); p.setString(10,carne); p.setString(11,constancia); p.executeUpdate();
        }
    }

    public List<SolicitudMatricula> listar() throws SQLException {
        String sql = "SELECT TOP 300 id_solicitud,codigo_seguimiento,dni,nombre,apellido,programa,correo,telefono,estado,fecha_solicitud,observacion_revision FROM dbo.solicitud_matricula ORDER BY CASE estado WHEN 'PENDIENTE' THEN 0 ELSE 1 END, fecha_solicitud DESC";
        List<SolicitudMatricula> lista = new ArrayList<>();
        try (Connection c = Conexion.getConnection(); PreparedStatement p=c.prepareStatement(sql); ResultSet r=p.executeQuery()) {
            while(r.next()) { SolicitudMatricula s=new SolicitudMatricula(); s.setId(r.getLong("id_solicitud")); s.setCodigo(r.getString("codigo_seguimiento")); s.setDni(r.getString("dni")); s.setNombre(r.getString("nombre")); s.setApellido(r.getString("apellido")); s.setPrograma(r.getString("programa")); s.setCorreo(r.getString("correo")); s.setTelefono(r.getString("telefono")); s.setEstado(r.getString("estado")); s.setObservacion(r.getString("observacion_revision")); Timestamp t=r.getTimestamp("fecha_solicitud"); if(t!=null)s.setFecha(t.toLocalDateTime()); lista.add(s); }
        }
        return lista;
    }

    public SolicitudMatricula obtenerPorCodigo(String codigo) throws SQLException {
        try(Connection c=Conexion.getConnection(); PreparedStatement p=c.prepareStatement("SELECT estado,fecha_solicitud FROM dbo.solicitud_matricula WHERE codigo_seguimiento=?")) {
            p.setString(1,codigo); try(ResultSet r=p.executeQuery()){if(!r.next())return null; SolicitudMatricula s=new SolicitudMatricula(); s.setEstado(r.getString(1)); Timestamp t=r.getTimestamp(2); if(t!=null)s.setFecha(t.toLocalDateTime()); return s;}
        }
    }

    public String rutaDocumento(long id, String columna) throws SQLException {
        if(!List.of("documento_dni_frente","documento_dni_reverso","documento_carne","documento_constancia").contains(columna)) throw new SQLException("Documento inválido.");
        try(Connection c=Conexion.getConnection(); PreparedStatement p=c.prepareStatement("SELECT "+columna+" FROM dbo.solicitud_matricula WHERE id_solicitud=? AND estado='PENDIENTE'")) {p.setLong(1,id);try(ResultSet r=p.executeQuery()){return r.next()?r.getString(1):null;}}
    }

    public java.util.Map<String,String> rutasPendientes(long id) throws SQLException {
        String sql="SELECT documento_dni_frente,documento_dni_reverso,documento_carne,documento_constancia FROM dbo.solicitud_matricula WHERE id_solicitud=? AND estado='PENDIENTE'";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){p.setLong(1,id);try(ResultSet r=p.executeQuery()){if(!r.next())throw new SQLException("Solicitud no encontrada.");java.util.Map<String,String> m=new java.util.HashMap<>();for(String col:List.of("documento_dni_frente","documento_dni_reverso","documento_carne","documento_constancia"))m.put(col,r.getString(col));return m;}}
    }

    public void resolver(long id, int revisor, String estado, String observacion, String dni, String programa) throws SQLException {
        String sqlUpdate="UPDATE dbo.estudiante SET estado_matricula='MATRICULADO' WHERE dni=? AND carrera=? AND estado=1";
        try(Connection c=Conexion.getConnection()) {
            c.setAutoCommit(false);
            try {
                try(PreparedStatement lock=c.prepareStatement("SELECT dni,programa FROM dbo.solicitud_matricula WITH (UPDLOCK,ROWLOCK) WHERE id_solicitud=? AND estado='PENDIENTE'")) {
                    lock.setLong(1,id); try(ResultSet r=lock.executeQuery()){if(!r.next())throw new SQLException("La solicitud ya fue revisada o no existe."); dni=r.getString(1); programa=r.getString(2);}
                }
                if("APROBADA".equals(estado)) try(PreparedStatement p=c.prepareStatement(sqlUpdate)){p.setString(1,dni);p.setString(2,programa);if(p.executeUpdate()!=1)throw new SQLException("No existe una ficha activa con ese DNI y programa. Registra o corrige primero el padrón institucional.");}
                try(PreparedStatement p=c.prepareStatement("UPDATE dbo.solicitud_matricula SET estado=?,fecha_revision=SYSDATETIME(),id_revisor=?,observacion_revision=?,documento_dni_frente=NULL,documento_dni_reverso=NULL,documento_carne=NULL,documento_constancia=NULL WHERE id_solicitud=? AND estado='PENDIENTE'")) {
                    p.setString(1,estado);p.setInt(2,revisor);p.setString(3,observacion);p.setLong(4,id);if(p.executeUpdate()!=1)throw new SQLException("No se pudo cerrar la solicitud.");
                }
                c.commit();
            } catch(SQLException e) { c.rollback(); throw e; } finally { c.setAutoCommit(true); }
        }
    }
}
