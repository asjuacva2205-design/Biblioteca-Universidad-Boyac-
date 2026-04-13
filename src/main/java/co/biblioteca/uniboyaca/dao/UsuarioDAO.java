package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Usuario;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {

    public Usuario autenticar(String documento, String password) throws SQLException {
        String sql = "SELECT * FROM usuario WHERE documento=? AND password=? AND estado='ACTIVO'";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, documento);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public List<Usuario> listarTodos() throws SQLException {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT * FROM usuario ORDER BY apellidos, nombres";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Usuario buscarPorId(int id) throws SQLException {
        String sql = "SELECT * FROM usuario WHERE id_usuario=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public List<Usuario> listarActivos() throws SQLException {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT * FROM usuario WHERE estado='ACTIVO' ORDER BY apellidos, nombres";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public boolean insertar(Usuario u) throws SQLException {
        String sql = "INSERT INTO usuario(documento, nombres, apellidos, email, telefono, tipo_usuario, estado, password) VALUES(?,?,?,?,?,?,?,?)";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, u.getDocumento());
            ps.setString(2, u.getNombres());
            ps.setString(3, u.getApellidos());
            ps.setString(4, u.getEmail());
            ps.setString(5, u.getTelefono());
            ps.setString(6, u.getTipoUsuario());
            ps.setString(7, u.getEstado() != null ? u.getEstado() : "ACTIVO");
            ps.setString(8, u.getPassword() != null ? u.getPassword() : "biblo123");
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizar(Usuario u) throws SQLException {
        String sql = "UPDATE usuario SET nombres=?, apellidos=?, email=?, telefono=?, tipo_usuario=?, estado=? WHERE id_usuario=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, u.getNombres());
            ps.setString(2, u.getApellidos());
            ps.setString(3, u.getEmail());
            ps.setString(4, u.getTelefono());
            ps.setString(5, u.getTipoUsuario());
            ps.setString(6, u.getEstado());
            ps.setInt(7, u.getIdUsuario());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        String sql = "UPDATE usuario SET estado='INACTIVO' WHERE id_usuario=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Actualiza únicamente los datos personales editables por el propio usuario
     * (nombres, apellidos, email, teléfono). No toca documento, rol ni estado.
     */
    public boolean actualizarPerfil(Usuario u) throws SQLException {
        String sql = "UPDATE usuario SET nombres=?, apellidos=?, email=?, telefono=? WHERE id_usuario=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, u.getNombres());
            ps.setString(2, u.getApellidos());
            ps.setString(3, u.getEmail());
            ps.setString(4, u.getTelefono());
            ps.setInt(5, u.getIdUsuario());
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Cambia la contraseña de un usuario por su ID.
     *
     * @param idUsuario ID del usuario en sesión
     * @param nuevaPassword Nueva contraseña en texto plano
     * @return true si se actualizó correctamente
     */
    public boolean cambiarPassword(int idUsuario, String nuevaPassword) throws SQLException {
        String sql = "UPDATE usuario SET password=? WHERE id_usuario=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, nuevaPassword);
            ps.setInt(2, idUsuario);
            return ps.executeUpdate() > 0;
        }
    }

    public int contarTotal() throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT COUNT(*) FROM usuario WHERE estado='ACTIVO'");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Usuario mapear(ResultSet rs) throws SQLException {
        Usuario u = new Usuario();
        u.setIdUsuario(rs.getInt("id_usuario"));
        u.setDocumento(rs.getString("documento"));
        u.setNombres(rs.getString("nombres"));
        u.setApellidos(rs.getString("apellidos"));
        u.setEmail(rs.getString("email"));
        u.setTelefono(rs.getString("telefono"));
        u.setTipoUsuario(rs.getString("tipo_usuario"));
        u.setEstado(rs.getString("estado"));
        try { u.setPassword(rs.getString("password")); } catch (SQLException ignored) {}
        return u;
    }
}