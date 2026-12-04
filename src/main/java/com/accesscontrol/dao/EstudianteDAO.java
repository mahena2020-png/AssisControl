package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.Estudiante;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/** Todo el SQL de la entidad Estudiante vive aquí para AccessControlIESTP. */
public class EstudianteDAO {

    /** Lista paginada de estudiantes activos, filtrando por código, nombre, apellido o DNI. */
    public List<Estudiante> listar(String buscar, int pagina, int porPagina) throws SQLException {
        String sql = "SELECT id_estudiante, codigo, codigo_carnet, nombre, apellido, dni, carrera, semestre, turno, estado, estado_matricula, fecha_registro " +
                "FROM dbo.estudiante " +
                "WHERE estado = 1 " +
                "  AND (codigo LIKE ? OR nombre LIKE ? OR apellido LIKE ? OR dni LIKE ?) " +
                "ORDER BY id_estudiante " +
                "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String patron = "%" + (buscar == null ? "" : buscar.trim()) + "%";
        int desde = Math.max(pagina - 1, 0) * porPagina;

        List<Estudiante> estudiantes = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, patron);
            ps.setString(2, patron);
            ps.setString(3, patron);
            ps.setString(4, patron);
            ps.setInt(5, desde);
            ps.setInt(6, porPagina);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    estudiantes.add(mapear(rs));
                }
            }
        }
        return estudiantes;
    }

    /** Cuenta cuántos estudiantes activos cumplen el mismo filtro que listar(), para la paginación. */
    public int contar(String buscar) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.estudiante " +
                "WHERE estado = 1 AND (codigo LIKE ? OR nombre LIKE ? OR apellido LIKE ? OR dni LIKE ?)";
        String patron = "%" + (buscar == null ? "" : buscar.trim()) + "%";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, patron);
            ps.setString(2, patron);
            ps.setString(3, patron);
            ps.setString(4, patron);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /** Cuenta el total de estudiantes activos para mostrar métricas en el Dashboard. */
    public int contarEstudiantes() throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.estudiante WHERE estado = 1";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int contarPorEstadoMatricula(String estadoMatricula) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.estudiante WHERE estado = 1 AND estado_matricula = ?";
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estadoMatricula);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getInt(1) : 0; }
        }
    }

    public Estudiante obtenerPorId(int idEstudiante) throws SQLException {
        String sql = "SELECT id_estudiante, codigo, codigo_carnet, nombre, apellido, dni, carrera, semestre, turno, estado, estado_matricula, fecha_registro " +
                "FROM dbo.estudiante WHERE id_estudiante = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapear(rs) : null;
            }
        }
    }

    /** Busca una ficha activa por DNI exacto, usada para autocompletar el registro de asistencia. */
    public Estudiante obtenerPorDni(String dni) throws SQLException {
        String sql = "SELECT id_estudiante, codigo, codigo_carnet, nombre, apellido, dni, carrera, semestre, turno, estado, estado_matricula, fecha_registro " +
                "FROM dbo.estudiante WHERE dni = ? AND estado = 1";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapear(rs) : null;
            }
        }
    }

    /** Busca una ficha activa por el identificador aleatorio impreso en el carné Code 128. */
    public Estudiante obtenerPorCodigoCarnet(String codigoCarnet) throws SQLException {
        String sql = "SELECT id_estudiante, codigo, codigo_carnet, nombre, apellido, dni, carrera, semestre, turno, estado, estado_matricula, fecha_registro " +
                "FROM dbo.estudiante WHERE codigo_carnet = ? AND estado = 1";
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, codigoCarnet);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? mapear(rs) : null; }
        }
    }

    /** Inserta un nuevo estudiante y asigna el ID generado al objeto. */
    public void insertar(Estudiante e) throws SQLException {
        String sql = "INSERT INTO dbo.estudiante (codigo, nombre, apellido, dni, carrera, semestre, turno, estado, estado_matricula) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, 1, 'PENDIENTE')";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, e.getCodigo());
            ps.setString(2, e.getNombre());
            ps.setString(3, e.getApellido());
            ps.setString(4, e.getDni());
            ps.setString(5, e.getCarrera());
            ps.setString(6, e.getSemestre());
            ps.setString(7, e.getTurno());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    e.setIdEstudiante(rs.getInt(1));
                }
            }
        }
    }

    public void actualizar(Estudiante e) throws SQLException {
        String sql = "UPDATE dbo.estudiante SET codigo = ?, nombre = ?, apellido = ?, dni = ?, carrera = ?, semestre = ?, turno = ? " +
                "WHERE id_estudiante = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, e.getCodigo());
            ps.setString(2, e.getNombre());
            ps.setString(3, e.getApellido());
            ps.setString(4, e.getDni());
            ps.setString(5, e.getCarrera());
            ps.setString(6, e.getSemestre());
            ps.setString(7, e.getTurno());
            ps.setInt(8, e.getIdEstudiante());
            ps.executeUpdate();
        }
    }

    /** Baja lógica: cambia el estado a 0 sin eliminar físicamente el registro. */
    public void eliminar(int idEstudiante) throws SQLException {
        String sql = "UPDATE dbo.estudiante SET estado = 0 WHERE id_estudiante = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idEstudiante);
            ps.executeUpdate();
        }
    }

    public void actualizarEstadoMatricula(int idEstudiante, String estadoMatricula) throws SQLException {
        if (!List.of("MATRICULADO", "NO_MATRICULADO", "PENDIENTE").contains(estadoMatricula)) {
            throw new SQLException("Estado de matrícula inválido.");
        }
        String sql = "UPDATE dbo.estudiante SET estado_matricula = ? WHERE id_estudiante = ? AND estado = 1";
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, estadoMatricula);
            ps.setInt(2, idEstudiante);
            if (ps.executeUpdate() != 1) throw new SQLException("No se encontró una ficha activa para actualizar.");
        }
    }

    /** Verifica si el DNI ya está registrado por otro estudiante diferente. */
    public boolean existeDni(String dni, int idExcluir) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.estudiante WHERE dni = ? AND id_estudiante <> ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            ps.setInt(2, idExcluir);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    private Estudiante mapear(ResultSet rs) throws SQLException {
        Estudiante e = new Estudiante();
        e.setIdEstudiante(rs.getInt("id_estudiante"));
        e.setCodigo(rs.getString("codigo"));
        e.setCodigoCarnet(rs.getString("codigo_carnet"));
        e.setNombre(rs.getString("nombre"));
        e.setApellido(rs.getString("apellido"));
        e.setDni(rs.getString("dni"));
        e.setCarrera(rs.getString("carrera"));
        e.setSemestre(rs.getString("semestre"));
        e.setTurno(rs.getString("turno"));
        e.setEstado(rs.getBoolean("estado"));
        e.setEstadoMatricula(rs.getString("estado_matricula"));
        Timestamp fecha = rs.getTimestamp("fecha_registro");
        if (fecha != null) {
            e.setFechaRegistro(fecha.toLocalDateTime());
        }
        return e;
    }
}
