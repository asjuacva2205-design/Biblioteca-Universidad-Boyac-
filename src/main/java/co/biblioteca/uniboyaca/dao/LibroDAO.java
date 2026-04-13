package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Libro;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LibroDAO {

    private static final String SELECT_BASE =
        "SELECT l.id_libro, l.titulo, l.isbn, l.anio_publicacion, l.num_paginas, " +
        "l.disponible, l.id_editorial, l.id_categoria, " +
        "COALESCE(l.descripcion,'') AS descripcion, " +
        "COALESCE(l.portada_url,'') AS portada_url, " +
        "e.nombre AS nombre_editorial, c.nombre AS nombre_categoria, " +
        "GROUP_CONCAT(CONCAT(a.nombres,' ',a.apellidos) SEPARATOR ', ') AS autores " +
        "FROM libro l " +
        "LEFT JOIN editorial e ON l.id_editorial = e.id_editorial " +
        "LEFT JOIN categoria c ON l.id_categoria = c.id_categoria " +
        "LEFT JOIN libro_autor la ON l.id_libro = la.id_libro " +
        "LEFT JOIN autor a ON la.id_autor = a.id_autor ";

    public List<Libro> listarTodos() throws SQLException {
        List<Libro> lista = new ArrayList<>();
        String sql = SELECT_BASE + "GROUP BY l.id_libro ORDER BY l.titulo";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public List<Libro> listarDisponibles() throws SQLException {
        List<Libro> lista = new ArrayList<>();
        String sql = SELECT_BASE + "GROUP BY l.id_libro HAVING l.disponible = 1 ORDER BY l.titulo";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Libro buscarPorId(int id) throws SQLException {
        String sql = SELECT_BASE + "WHERE l.id_libro = ? GROUP BY l.id_libro";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public List<Libro> buscarPorTitulo(String texto) throws SQLException {
        List<Libro> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE l.titulo LIKE ? OR l.isbn LIKE ? GROUP BY l.id_libro ORDER BY l.titulo";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, "%" + texto + "%");
            ps.setString(2, "%" + texto + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public List<Libro> listarFiltrados(String estado, String categoria) throws SQLException {
        List<Libro> lista = new ArrayList<>();
        StringBuilder where = new StringBuilder("WHERE 1=1 ");
        if (estado != null && !estado.isEmpty()) {
            if ("disponible".equalsIgnoreCase(estado)) where.append("AND l.disponible=1 ");
            else if ("prestado".equalsIgnoreCase(estado)) where.append("AND l.disponible=0 ");
        }
        if (categoria != null && !categoria.isEmpty()) {
            where.append("AND c.nombre=? ");
        }
        String sql = SELECT_BASE + where + "GROUP BY l.id_libro ORDER BY l.titulo";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            if (categoria != null && !categoria.isEmpty()) ps.setString(1, categoria);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapear(rs));
            }
        }
        return lista;
    }

    public boolean insertar(Libro l) throws SQLException {
        String sql = "INSERT INTO libro(titulo, isbn, anio_publicacion, num_paginas, id_editorial, id_categoria, disponible, descripcion, portada_url) VALUES(?,?,?,?,?,?,1,?,?)";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, l.getTitulo());
            ps.setString(2, l.getIsbn());
            ps.setInt(3, l.getAnioPublicacion());
            ps.setInt(4, l.getNumeroPaginas());
            ps.setInt(5, l.getIdEditorial());
            ps.setInt(6, l.getIdCategoria());
            ps.setString(7, l.getDescripcion());
            ps.setString(8, l.getPortadaUrl());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        l.setIdLibro(generatedKeys.getInt(1));
                    }
                }
            }
            return rows > 0;
        }
    }
    
    public boolean insertarLibroAutor(int idLibro, int idAutor) throws SQLException {
        // Primero eliminar relaciones existentes
        String deleteSql = "DELETE FROM libro_autor WHERE id_libro=?";
        String insertSql = "INSERT INTO libro_autor(id_libro, id_autor) VALUES(?,?)";
        try (Connection cn = ConexionDB.obtenerConexion()) {
            try (PreparedStatement psDelete = cn.prepareStatement(deleteSql)) {
                psDelete.setInt(1, idLibro);
                psDelete.executeUpdate();
            }
            try (PreparedStatement psInsert = cn.prepareStatement(insertSql)) {
                psInsert.setInt(1, idLibro);
                psInsert.setInt(2, idAutor);
                return psInsert.executeUpdate() > 0;
            }
        }
    }
    
    public int obtenerAutorDeLibro(int idLibro) throws SQLException {
        String sql = "SELECT id_autor FROM libro_autor WHERE id_libro=? LIMIT 1";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idLibro);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("id_autor");
            }
        }
        return 0;
    }

    public boolean actualizar(Libro l) throws SQLException {
        String sql = "UPDATE libro SET titulo=?, isbn=?, anio_publicacion=?, num_paginas=?, id_editorial=?, id_categoria=?, descripcion=?, portada_url=? WHERE id_libro=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, l.getTitulo());
            ps.setString(2, l.getIsbn());
            ps.setInt(3, l.getAnioPublicacion());
            ps.setInt(4, l.getNumeroPaginas());
            ps.setInt(5, l.getIdEditorial());
            ps.setInt(6, l.getIdCategoria());
            ps.setString(7, l.getDescripcion());
            ps.setString(8, l.getPortadaUrl());
            ps.setInt(9, l.getIdLibro());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        String sql = "DELETE FROM libro WHERE id_libro=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizarDisponibilidad(int id, boolean disponible) throws SQLException {
        String sql = "UPDATE libro SET disponible=? WHERE id_libro=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setBoolean(1, disponible);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public int contarTotal() throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT COUNT(*) FROM libro");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public int contarDisponibles() throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT COUNT(*) FROM libro WHERE disponible=1");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Libro mapear(ResultSet rs) throws SQLException {
        Libro l = new Libro();
        l.setIdLibro(rs.getInt("id_libro"));
        l.setTitulo(rs.getString("titulo"));
        l.setIsbn(rs.getString("isbn"));
        l.setAnioPublicacion(rs.getInt("anio_publicacion"));
        l.setNumeroPaginas(rs.getInt("num_paginas"));
        l.setDisponible(rs.getBoolean("disponible"));
        l.setIdEditorial(rs.getInt("id_editorial"));
        l.setIdCategoria(rs.getInt("id_categoria"));
        l.setDescripcion(rs.getString("descripcion"));
        l.setPortadaUrl(rs.getString("portada_url"));
        l.setNombreEditorial(rs.getString("nombre_editorial"));
        l.setNombreCategoria(rs.getString("nombre_categoria"));
        l.setAutores(rs.getString("autores"));
        return l;
    }
}
