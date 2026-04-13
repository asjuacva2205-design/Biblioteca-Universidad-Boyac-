package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Editorial;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class EditorialDAO {

    public List<Editorial> listarTodos() throws SQLException {
        List<Editorial> lista = new ArrayList<>();
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT * FROM editorial ORDER BY nombre");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Editorial buscarPorId(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT * FROM editorial WHERE id_editorial=?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public boolean insertar(Editorial e) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("INSERT INTO editorial(nombre, pais, sitio_web) VALUES(?,?,?)")) {
            ps.setString(1, e.getNombre());
            ps.setString(2, e.getPais());
            ps.setString(3, e.getSitioWeb());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizar(Editorial e) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("UPDATE editorial SET nombre=?, pais=?, sitio_web=? WHERE id_editorial=?")) {
            ps.setString(1, e.getNombre());
            ps.setString(2, e.getPais());
            ps.setString(3, e.getSitioWeb());
            ps.setInt(4, e.getIdEditorial());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("DELETE FROM editorial WHERE id_editorial=?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Editorial mapear(ResultSet rs) throws SQLException {
        Editorial e = new Editorial();
        e.setIdEditorial(rs.getInt("id_editorial"));
        e.setNombre(rs.getString("nombre"));
        e.setPais(rs.getString("pais"));
        e.setSitioWeb(rs.getString("sitio_web"));
        return e;
    }
}
