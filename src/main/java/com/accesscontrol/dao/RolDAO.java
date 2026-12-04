package com.accesscontrol.dao;

import com.accesscontrol.config.Conexion;
import com.accesscontrol.model.Rol;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Todo el SQL de la tabla rol vive aquí para AccessControlIESTP. */
public class RolDAO {

    /** Roles asignables desde Administración; Estudiante se crea solo desde su portal. */
    public List<Rol> listarAsignables() throws SQLException {
        String sql = "SELECT id_rol, nombre FROM dbo.rol WHERE nombre IN ('Administrador','Vigilante','Docente') ORDER BY nombre";
        List<Rol> roles = new ArrayList<>();
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                roles.add(mapear(rs));
            }
        }
        return roles;
    }

    public boolean esRolAsignable(int idRol) throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.rol WHERE id_rol = ? AND nombre IN ('Administrador','Vigilante','Docente')";
        try (Connection con = Conexion.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idRol);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) == 1; }
        }
    }

    /** Cuenta los roles existentes, para la tarjeta del dashboard institucional. */
    public int contar() throws SQLException {
        String sql = "SELECT COUNT(*) FROM dbo.rol";
        try (Connection con = Conexion.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Rol mapear(ResultSet rs) throws SQLException {
        Rol rol = new Rol();
        rol.setIdRol(rs.getInt("id_rol"));
        rol.setNombre(rs.getString("nombre"));
        return rol;
    }
}
