package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.Persona;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Todo el SQL de la tabla persona / visitantes vive aquí para AccessControlIESTP.
 * Utiliza PreparedStatement con "?", try-with-resources y baja lógica.
 */
public class PersonaDAO {

    /** Lista paginada de personas activas, filtrando por nombre/apellido/DNI. */
    public List<Persona> listar(String buscar, int pagina, int porPagina) throws SQLException {
        String sql = "SELECT id_persona, nombre, apellido, dni, telefono, estado, fecha_registro " +
                "FROM dbo.persona " +
                "WHERE estado = 1 " +
                "  AND (nombre LIKE ? OR apellido LIKE ? OR dni LIKE ?) " +
                "ORDER BY id_persona " +
                "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String patron = "%" + (buscar == null ? "" : buscar.trim()) + "%";
        int desde = Math.max(pagina - 1, 0) * porPagina;

        List<Persona> personas = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, patron);
            ps.setString(2, patron);
            ps.setString(3, patron);
            ps.setInt(4, desde);
            ps.setInt(5, porPagina);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    personas.add(mapear(rs));
                }
            }
        }
        return personas;
    }

    /** Cuenta cuántas personas activas cumplen el mismo filtro que listar(), para la paginación. */
    public int contar(String buscar) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.persona " +
                "WHERE estado = 1 AND (nombre LIKE ? OR apellido LIKE ? OR dni LIKE ?)";
        String patron = "%" + (buscar == null ? "" : buscar.trim()) + "%";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, patron);
            ps.setString(2, patron);
            ps.setString(3, patron);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public Persona obtenerPorId(int idPersona) throws SQLException {
        String sql = "SELECT id_persona, nombre, apellido, dni, telefono, estado, fecha_registro " +
                "FROM dbo.persona WHERE id_persona = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersona);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapear(rs) : null;
            }
        }
    }

    /** Inserta una persona nueva y deja el id generado en el propio objeto. */
    public void insertar(Persona p) throws SQLException {
        String sql = "INSERT INTO dbo.persona (nombre, apellido, dni, telefono, estado) VALUES (?, ?, ?, ?, 1)";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getApellido());
            ps.setString(3, p.getDni());
            ps.setString(4, p.getTelefono());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    p.setIdPersona(rs.getInt(1));
                }
            }
        }
    }

    public void actualizar(Persona p) throws SQLException {
        String sql = "UPDATE dbo.persona SET nombre = ?, apellido = ?, dni = ?, telefono = ? WHERE id_persona = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getNombre());
            ps.setString(2, p.getApellido());
            ps.setString(3, p.getDni());
            ps.setString(4, p.getTelefono());
            ps.setInt(5, p.getIdPersona());
            ps.executeUpdate();
        }
    }

    /** Baja lógica: nunca se borra la fila, solo se marca estado = 0. */
    public void eliminar(int idPersona) throws SQLException {
        String sql = "UPDATE dbo.persona SET estado = 0 WHERE id_persona = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idPersona);
            ps.executeUpdate();
        }
    }

    /** true si el DNI ya está usado por OTRA persona (idExcluir = el propio id al editar, 0 al crear). */
    public boolean existeDni(String dni, int idExcluir) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.persona WHERE dni = ? AND id_persona <> ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dni);
            ps.setInt(2, idExcluir);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    private Persona mapear(ResultSet rs) throws SQLException {
        Persona p = new Persona();
        p.setIdPersona(rs.getInt("id_persona"));
        p.setNombre(rs.getString("nombre"));
        p.setApellido(rs.getString("apellido"));
        p.setDni(rs.getString("dni"));
        p.setTelefono(rs.getString("telefono"));
        p.setEstado(rs.getBoolean("estado"));
        Timestamp fecha = rs.getTimestamp("fecha_registro");
        if (fecha != null) {
            p.setFechaRegistro(fecha.toLocalDateTime());
        }
        return p;
    }
}