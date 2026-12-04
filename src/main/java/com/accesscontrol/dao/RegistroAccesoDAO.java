package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.RegistroAcceso;
import com.accesscontrol.model.ResumenAccesos;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Capa de acceso a datos para la tabla dbo.registro_acceso en AccessControlIESTP.
 * Gestiona el control de asistencias e ingresos/salidas con PreparedStatement y try-with-resources.
 */
public class RegistroAccesoDAO {

    /** Marcaciones propias del DNI autenticado; no acepta filtros enviados por el navegador. */
    public List<RegistroAcceso> listarPorDni(String dni) throws SQLException {
        String sql = "SELECT TOP (100) id, tipo_acceso, estado, fecha_registro FROM dbo.registro_acceso " +
                "WHERE dni_estudiante = ? AND tipo_persona = 'ESTUDIANTE' ORDER BY fecha_registro DESC";
        List<RegistroAcceso> lista = new ArrayList<>();
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RegistroAcceso ra = new RegistroAcceso();
                    ra.setId(rs.getInt("id"));
                    ra.setTipoAcceso(rs.getString("tipo_acceso"));
                    ra.setEstado(rs.getString("estado"));
                    Timestamp fecha = rs.getTimestamp("fecha_registro");
                    if (fecha != null) ra.setFechaRegistro(fecha.toLocalDateTime());
                    lista.add(ra);
                }
            }
        }
        return lista;
    }

    /** Totales históricos de asistencia propios del alumno autenticado. */
    public ResumenAccesos obtenerResumenPorDni(String dni) throws SQLException {
        String sql = "SELECT COUNT(*) AS total, " +
                "ISNULL(SUM(CASE WHEN tipo_acceso = 'INGRESO' THEN 1 ELSE 0 END), 0) AS ingresos, " +
                "ISNULL(SUM(CASE WHEN tipo_acceso = 'SALIDA' THEN 1 ELSE 0 END), 0) AS salidas " +
                "FROM dbo.registro_acceso WHERE dni_estudiante = ? AND tipo_persona = 'ESTUDIANTE' AND estado = 'COMPLETADO'";
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? new ResumenAccesos(rs.getInt("total"), rs.getInt("ingresos"), rs.getInt("salidas")) : new ResumenAccesos();
            }
        }
    }

    /** Historial privado de la cuenta docente autenticada. */
    public List<RegistroAcceso> listarPorDniDocente(String dni) throws SQLException {
        String sql="SELECT TOP (100) id,tipo_acceso,estado,fecha_registro FROM dbo.registro_acceso WHERE dni_estudiante=? AND tipo_persona='DOCENTE' ORDER BY fecha_registro DESC";
        List<RegistroAcceso> lista=new ArrayList<>();
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){p.setString(1,dni);try(ResultSet r=p.executeQuery()){while(r.next()){RegistroAcceso a=new RegistroAcceso();a.setId(r.getInt("id"));a.setTipoAcceso(r.getString("tipo_acceso"));a.setEstado(r.getString("estado"));Timestamp t=r.getTimestamp("fecha_registro");if(t!=null)a.setFechaRegistro(t.toLocalDateTime());lista.add(a);}}}
        return lista;
    }

    public List<RegistroAcceso> listarPorDniDocente(String dni, java.time.LocalDate desde, java.time.LocalDate hasta, String tipo) throws SQLException {
        StringBuilder sql=new StringBuilder("SELECT TOP(300) id,tipo_acceso,estado,fecha_registro FROM dbo.registro_acceso WHERE dni_estudiante=? AND tipo_persona='DOCENTE' ");
        if(desde!=null)sql.append("AND fecha_registro>=? ");if(hasta!=null)sql.append("AND fecha_registro<? ");if(tipo!=null&&!tipo.isBlank())sql.append("AND tipo_acceso=? ");sql.append("ORDER BY fecha_registro DESC");
        List<RegistroAcceso> lista=new ArrayList<>();try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql.toString())){int i=1;p.setString(i++,dni);if(desde!=null)p.setDate(i++,Date.valueOf(desde));if(hasta!=null)p.setDate(i++,Date.valueOf(hasta.plusDays(1)));if(tipo!=null&&!tipo.isBlank())p.setString(i,tipo);try(ResultSet r=p.executeQuery()){while(r.next()){RegistroAcceso a=new RegistroAcceso();a.setId(r.getInt("id"));a.setTipoAcceso(r.getString("tipo_acceso"));a.setEstado(r.getString("estado"));Timestamp t=r.getTimestamp("fecha_registro");if(t!=null)a.setFechaRegistro(t.toLocalDateTime());lista.add(a);}}}return lista;
    }

    public ResumenAccesos obtenerResumenPorDniDocente(String dni) throws SQLException {
        String sql="SELECT COUNT(*) AS total,ISNULL(SUM(CASE WHEN tipo_acceso='INGRESO' THEN 1 ELSE 0 END),0) AS ingresos,ISNULL(SUM(CASE WHEN tipo_acceso='SALIDA' THEN 1 ELSE 0 END),0) AS salidas FROM dbo.registro_acceso WHERE dni_estudiante=? AND tipo_persona='DOCENTE' AND estado='COMPLETADO'";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql)){p.setString(1,dni);try(ResultSet r=p.executeQuery()){return r.next()?new ResumenAccesos(r.getInt("total"),r.getInt("ingresos"),r.getInt("salidas")):new ResumenAccesos();}}
    }

    // -------------------------------------------------------------------------
    // LISTAR ACCESOS
    // -------------------------------------------------------------------------

    /**
     * Devuelve los últimos registros de acceso ordenados por fecha descendente.
     * Incluye los datos del estudiante y el usuario registrador.
     */
    public List<RegistroAcceso> listar(String buscar, String estado) throws SQLException {
        StringBuilder sql = new StringBuilder(
                        "SELECT ra.id, ra.tipo_acceso, ra.tipo_persona, ra.dni_estudiante, ra.observacion, ra.estado, ra.id_usuario, " +
                        "ra.fecha_registro, " +
                        "COALESCE(e.nombre + ' ' + e.apellido, udoc.nombres + ' ' + udoc.apellidos, 'Registro no vinculado') AS estudiante_nombre, " +
                        "COALESCE(e.codigo, CASE WHEN ra.tipo_persona='DOCENTE' THEN 'DOCENTE' END, '-') AS estudiante_codigo, " +
                        "COALESCE(e.carrera, doc.especialidad, CASE WHEN ra.tipo_persona='DOCENTE' THEN 'Personal docente' END, '-') AS estudiante_carrera, " +
                        "ISNULL(u.nombres + ' ' + u.apellidos, 'Sistema') AS usuario_nombre " +
                        "FROM dbo.registro_acceso ra " +
                        "LEFT JOIN dbo.estudiante e ON ra.tipo_persona='ESTUDIANTE' AND e.dni = ra.dni_estudiante " +
                        "LEFT JOIN dbo.usuario udoc ON ra.tipo_persona='DOCENTE' AND udoc.dni=ra.dni_estudiante " +
                        "LEFT JOIN dbo.docente doc ON doc.id_usuario=udoc.id_usuario " +
                        "LEFT JOIN dbo.usuario u ON u.id_usuario = ra.id_usuario " +
                        "WHERE 1=1 ");

        if (estado != null && !estado.isBlank()) {
            sql.append("AND ra.estado = ? ");
        }
        if (buscar != null && !buscar.isBlank()) {
            sql.append("AND (ra.dni_estudiante LIKE ? OR e.nombre LIKE ? OR e.apellido LIKE ? OR e.codigo LIKE ? OR udoc.nombres LIKE ? OR udoc.apellidos LIKE ?) ");
        }
        sql.append("ORDER BY ra.fecha_registro DESC");

        List<RegistroAcceso> lista = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {

            int idx = 1;
            if (estado != null && !estado.isBlank()) {
                ps.setString(idx++, estado);
            }
            if (buscar != null && !buscar.isBlank()) {
                String p = "%" + buscar.trim() + "%";
                ps.setString(idx++, p);
                ps.setString(idx++, p);
                ps.setString(idx++, p);
                ps.setString(idx++, p);
                ps.setString(idx++, p);
                ps.setString(idx, p);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearAcceso(rs));
                }
            }
        }
        return lista;
    }

    /** Registros recientes para la vista general. */
    public List<RegistroAcceso> listarRecientes(int limite) throws SQLException {
        int max = Math.max(1, Math.min(limite, 10));
        String sql = "SELECT TOP " + max + " ra.id, ra.tipo_acceso, ra.tipo_persona, ra.dni_estudiante, ra.observacion, ra.estado, ra.id_usuario, " +
                "ra.fecha_registro, " +
                "ISNULL(e.nombre + ' ' + e.apellido, 'Externo / Desconocido') AS estudiante_nombre, " +
                "ISNULL(e.codigo, '-') AS estudiante_codigo, ISNULL(e.carrera, '-') AS estudiante_carrera, " +
                "ISNULL(u.nombres + ' ' + u.apellidos, 'Sistema') AS usuario_nombre " +
                "FROM dbo.registro_acceso ra " +
                "LEFT JOIN dbo.estudiante e ON ra.tipo_persona='ESTUDIANTE' AND e.dni = ra.dni_estudiante " +
                "LEFT JOIN dbo.usuario u ON u.id_usuario = ra.id_usuario " +
                "WHERE ra.tipo_persona='ESTUDIANTE' ORDER BY ra.fecha_registro DESC";
        List<RegistroAcceso> lista = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapearAcceso(rs));
        }
        return lista;
    }

    /**
     * Obtiene un registro de acceso por su ID.
     */
    public RegistroAcceso obtenerPorId(int id) throws SQLException {
        String sql = "SELECT ra.id, ra.tipo_acceso, ra.tipo_persona, ra.dni_estudiante, ra.observacion, ra.estado, ra.id_usuario, " +
                "ra.fecha_registro, " +
                "COALESCE(e.nombre + ' ' + e.apellido, udoc.nombres + ' ' + udoc.apellidos, 'Registro no vinculado') AS estudiante_nombre, " +
                "COALESCE(e.codigo, CASE WHEN ra.tipo_persona='DOCENTE' THEN 'DOCENTE' END, '-') AS estudiante_codigo, " +
                "COALESCE(e.carrera, doc.especialidad, CASE WHEN ra.tipo_persona='DOCENTE' THEN 'Personal docente' END, '-') AS estudiante_carrera, " +
                "ISNULL(u.nombres + ' ' + u.apellidos, 'Sistema') AS usuario_nombre " +
                "FROM dbo.registro_acceso ra " +
                "LEFT JOIN dbo.estudiante e ON ra.tipo_persona='ESTUDIANTE' AND e.dni = ra.dni_estudiante " +
                "LEFT JOIN dbo.usuario udoc ON ra.tipo_persona='DOCENTE' AND udoc.dni=ra.dni_estudiante " +
                "LEFT JOIN dbo.docente doc ON doc.id_usuario=udoc.id_usuario " +
                "LEFT JOIN dbo.usuario u ON u.id_usuario = ra.id_usuario " +
                "WHERE ra.id = ?";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearAcceso(rs);
                }
            }
        }
        return null;
    }

    // -------------------------------------------------------------------------
    // REGISTRAR ACCESO
    // -------------------------------------------------------------------------

    /**
     * Persiste un nuevo registro de acceso o asistencia en el instituto.
     */
    public void registrar(RegistroAcceso acceso) throws SQLException {
        String sqlAcceso = "INSERT INTO dbo.registro_acceso " +
                "(tipo_acceso, tipo_persona, dni_estudiante, observacion, estado, id_usuario, fecha_registro) " +
                "SELECT ?, 'ESTUDIANTE', ?, ?, 'COMPLETADO', ?, SYSDATETIME() " +
                "WHERE EXISTS (SELECT 1 FROM dbo.estudiante WHERE dni = ? AND estado = 1 AND estado_matricula = 'MATRICULADO')";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sqlAcceso, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, acceso.getTipoAcceso());
            ps.setString(2, acceso.getDniEstudiante());
            ps.setString(3, acceso.getObservacion());
            if (acceso.getIdUsuario() > 0) {
                ps.setInt(4, acceso.getIdUsuario());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, acceso.getDniEstudiante());
            if (ps.executeUpdate() != 1) {
                throw new SQLException("La ficha no tiene matrícula vigente. No se autorizó el ingreso ni se creó una marcación.");
            }

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    acceso.setId(rs.getInt(1));
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // ANULAR ACCESO
    // -------------------------------------------------------------------------

    /**
     * Cambia el estado del registro de acceso a ANULADO.
     */
    public void anular(int idAcceso) throws SQLException {
        String sqlAnular = "UPDATE dbo.registro_acceso SET estado = 'ANULADO' WHERE id = ? AND estado = 'COMPLETADO'";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sqlAnular)) {
            ps.setInt(1, idAcceso);
            int filas = ps.executeUpdate();
            if (filas == 0) {
                throw new SQLException("El registro de acceso ya está anulado o no existe.");
            }
        }
    }

    // -------------------------------------------------------------------------
    // RESUMEN / KPI
    // -------------------------------------------------------------------------

    /**
     * Obtiene los KPI e indicadores de accesos y asistencias del día actual en el IESTP.
     */
    public ResumenAccesos obtenerResumenDia() throws SQLException {
        String sql = "SELECT COUNT(*) AS total_accesos, " +
                "ISNULL(SUM(CASE WHEN tipo_acceso = 'INGRESO' THEN 1 ELSE 0 END), 0) AS total_ingresos, " +
                "ISNULL(SUM(CASE WHEN tipo_acceso = 'SALIDA' THEN 1 ELSE 0 END), 0) AS total_salidas " +
                "FROM dbo.registro_acceso " +
                "WHERE estado = 'COMPLETADO' " +
                "AND CAST(fecha_registro AS DATE) = CAST(SYSDATETIME() AS DATE)";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return new ResumenAccesos(
                        rs.getInt("total_accesos"),
                        rs.getInt("total_ingresos"),
                        rs.getInt("total_salidas")
                );
            }
        }
        return new ResumenAccesos();
    }

    public ResumenAccesos obtenerResumenDiaEstudiantes() throws SQLException {
        String sql="SELECT COUNT(*) AS total_accesos,ISNULL(SUM(CASE WHEN tipo_acceso='INGRESO' THEN 1 ELSE 0 END),0) AS total_ingresos,ISNULL(SUM(CASE WHEN tipo_acceso='SALIDA' THEN 1 ELSE 0 END),0) AS total_salidas FROM dbo.registro_acceso WHERE tipo_persona='ESTUDIANTE' AND estado='COMPLETADO' AND CAST(fecha_registro AS DATE)=CAST(SYSDATETIME() AS DATE)";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql);ResultSet r=p.executeQuery()){return r.next()?new ResumenAccesos(r.getInt("total_accesos"),r.getInt("total_ingresos"),r.getInt("total_salidas")):new ResumenAccesos();}
    }

    /** Inserta una marcación de docente solo si su cuenta activa conserva el rol Docente. */
    public void registrarDocente(RegistroAcceso acceso) throws SQLException {
        String sql="INSERT INTO dbo.registro_acceso(tipo_acceso,tipo_persona,dni_estudiante,observacion,estado,id_usuario,fecha_registro) SELECT ?, 'DOCENTE', ?, ?, 'COMPLETADO', ?, SYSDATETIME() WHERE EXISTS (SELECT 1 FROM dbo.usuario u INNER JOIN dbo.rol r ON r.id_rol=u.id_rol WHERE u.dni=? AND u.estado=1 AND r.nombre='Docente')";
        try(Connection c=Conexion.getConnection();PreparedStatement p=c.prepareStatement(sql,Statement.RETURN_GENERATED_KEYS)){
            p.setString(1,acceso.getTipoAcceso());p.setString(2,acceso.getDniEstudiante());p.setString(3,acceso.getObservacion());if(acceso.getIdUsuario()>0)p.setInt(4,acceso.getIdUsuario());else p.setNull(4,Types.INTEGER);p.setString(5,acceso.getDniEstudiante());
            if(p.executeUpdate()!=1)throw new SQLException("La cuenta docente no está activa o su perfil docente no está registrado.");
            try(ResultSet keys=p.getGeneratedKeys()){if(keys.next())acceso.setId(keys.getInt(1));}
        }
    }

    // -------------------------------------------------------------------------
    // UTILIDADES PRIVADAS / MAPEADOR
    // -------------------------------------------------------------------------

    private RegistroAcceso mapearAcceso(ResultSet rs) throws SQLException {
        RegistroAcceso ra = new RegistroAcceso();
        ra.setId(rs.getInt("id"));
        ra.setTipoAcceso(rs.getString("tipo_acceso"));
        ra.setTipoPersona(rs.getString("tipo_persona"));
        ra.setDniEstudiante(rs.getString("dni_estudiante"));
        ra.setObservacion(rs.getString("observacion"));
        ra.setEstado(rs.getString("estado"));
        ra.setIdUsuario(rs.getInt("id_usuario"));
        ra.setEstudianteNombre(rs.getString("estudiante_nombre"));
        ra.setEstudianteCodigo(rs.getString("estudiante_codigo"));
        ra.setEstudianteCarrera(rs.getString("estudiante_carrera"));
        ra.setUsuarioNombre(rs.getString("usuario_nombre"));

        Timestamp fr = rs.getTimestamp("fecha_registro");
        if (fr != null) {
            ra.setFechaRegistro(fr.toLocalDateTime());
        }

        return ra;
    }
}
