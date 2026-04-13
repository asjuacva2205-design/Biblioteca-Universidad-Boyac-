package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Autor;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AutorDAO {

    public List<Autor> listarTodos() throws SQLException {
        List<Autor> lista = new ArrayList<>();
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT * FROM autor ORDER BY apellidos, nombres");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Autor buscarPorId(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT * FROM autor WHERE id_autor=?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public boolean insertar(Autor a) throws SQLException {
        String sql = "INSERT INTO autor(nombres, apellidos, nacionalidad, fecha_nacimiento) VALUES(?,?,?,?)";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, a.getNombres());
            ps.setString(2, a.getApellidos());
            ps.setString(3, a.getNacionalidad());
            ps.setDate(4, a.getFechaNacimiento());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizar(Autor a) throws SQLException {
        String sql = "UPDATE autor SET nombres=?, apellidos=?, nacionalidad=?, fecha_nacimiento=? WHERE id_autor=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, a.getNombres());
            ps.setString(2, a.getApellidos());
            ps.setString(3, a.getNacionalidad());
            ps.setDate(4, a.getFechaNacimiento());
            ps.setInt(5, a.getIdAutor());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("DELETE FROM autor WHERE id_autor=?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Autor mapear(ResultSet rs) throws SQLException {
        Autor a = new Autor();
        a.setIdAutor(rs.getInt("id_autor"));
        a.setNombres(rs.getString("nombres"));
        a.setApellidos(rs.getString("apellidos"));
        a.setNacionalidad(rs.getString("nacionalidad"));
        a.setFechaNacimiento(rs.getDate("fecha_nacimiento"));
        return a;
    }
}
