package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.Recurso;
import com.accesscontrol.model.ResumenRecursos;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Capa de acceso a datos para la gestión de equipos y recursos en AccessControlIESTP.
 * Utiliza PreparedStatement con parámetros tipados y try-with-resources.
 */
public class RecursoDAO {

    private static final String SQL_SELECT_CAMPOS =
            "SELECT id, codigo, nombre, descripcion, categoria, stock, estado, fecha_creacion, fecha_actualizacion ";

    /**
     * Lista todos los recursos activos filtrados opcionalmente por código, nombre o categoría.
     */
    public List<Recurso> listar(String buscar) throws SQLException {
        StringBuilder sql = new StringBuilder(SQL_SELECT_CAMPOS);
        sql.append("FROM dbo.recurso WHERE estado = 1 ");

        boolean tieneFiltro = buscar != null && !buscar.trim().isEmpty();
        if (tieneFiltro) {
            sql.append("AND (codigo LIKE ? OR nombre LIKE ? OR categoria LIKE ?) ");
        }
        sql.append("ORDER BY id DESC");

        List<Recurso> lista = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {

            if (tieneFiltro) {
                String patron = "%" + buscar.trim() + "%";
                ps.setString(1, patron);
                ps.setString(2, patron);
                ps.setString(3, patron);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapear(rs));
                }
            }
        }
        return lista;
    }

    /**
     * Obtiene un recurso activo por su identificador primario.
     */
    public Recurso obtenerPorId(int id) throws SQLException {
        String sql = SQL_SELECT_CAMPOS + "FROM dbo.recurso WHERE id = ? AND estado = 1";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }
        return null;
    }

    /**
     * Valida si un código ya se encuentra asignado a otro equipo activo.
     */
    public boolean existeCodigo(String codigo, int idExcluir) throws SQLException {
        String sql = "SELECT 1 FROM dbo.recurso WHERE codigo = ? AND id <> ? AND estado = 1";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, codigo != null ? codigo.trim() : "");
            ps.setInt(2, idExcluir);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Registra un nuevo equipo en la base de datos y recupera el ID generado.
     */
    public void insertar(Recurso r) throws SQLException {
        String sql = "INSERT INTO dbo.recurso (codigo, nombre, descripcion, categoria, stock, estado, fecha_creacion) " +
                "VALUES (?, ?, ?, ?, ?, 1, SYSDATETIME())";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, r.getCodigo());
            ps.setString(2, r.getNombre());
            ps.setString(3, r.getDescripcion());
            ps.setString(4, r.getCategoria());
            ps.setInt(5, r.getStock());

            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    r.setId(rs.getInt(1));
                }
            }
        }
    }

    /**
     * Actualiza la información completa de un equipo existente.
     */
    public void actualizar(Recurso r) throws SQLException {
        String sql = "UPDATE dbo.recurso SET " +
                "codigo = ?, " +
                "nombre = ?, " +
                "descripcion = ?, " +
                "categoria = ?, " +
                "stock = ?, " +
                "fecha_actualizacion = SYSDATETIME() " +
                "WHERE id = ? AND estado = 1";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, r.getCodigo());
            ps.setString(2, r.getNombre());
            ps.setString(3, r.getDescripcion());
            ps.setString(4, r.getCategoria());
            ps.setInt(5, r.getStock());
            ps.setInt(6, r.getId());

            ps.executeUpdate();
        }
    }

    /**
     * Realiza la desactivación o baja lógica de un equipo.
     */
    public void eliminar(int id) throws SQLException {
        String sql = "UPDATE dbo.recurso SET estado = 0, fecha_actualizacion = SYSDATETIME() WHERE id = ?";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    /**
     * Obtiene el resumen consolidado de los recursos tecnológicos del instituto.
     */
    public ResumenRecursos obtenerResumenRecursos() throws SQLException {
        String sql = "SELECT " +
                "COUNT(*) AS total_recursos, " +
                "ISNULL(SUM(CASE WHEN stock <= 0 THEN 1 ELSE 0 END), 0) AS agotados, " +
                "ISNULL(SUM(stock), 0) AS stock_total " +
                "FROM dbo.recurso WHERE estado = 1";

        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                int total = rs.getInt("total_recursos");
                int agotados = rs.getInt("agotados");
                int stockTotal = rs.getInt("stock_total");
                return new ResumenRecursos(total, agotados, stockTotal);
            }
        }
        return new ResumenRecursos();
    }

    /**
     * Convierte una fila de ResultSet a una instancia de Recurso.
     */
    private Recurso mapear(ResultSet rs) throws SQLException {
        Recurso r = new Recurso();
        r.setId(rs.getInt("id"));
        r.setCodigo(rs.getString("codigo"));
        r.setNombre(rs.getString("nombre"));
        r.setDescripcion(rs.getString("descripcion"));
        r.setCategoria(rs.getString("categoria"));
        r.setStock(rs.getInt("stock"));
        r.setEstado(rs.getBoolean("estado"));

        Timestamp fc = rs.getTimestamp("fecha_creacion");
        if (fc != null) {
            r.setFechaCreacion(fc.toLocalDateTime());
        }

        Timestamp fa = rs.getTimestamp("fecha_actualizacion");
        if (fa != null) {
            r.setFechaActualizacion(fa.toLocalDateTime());
        }

        return r;
    }
}