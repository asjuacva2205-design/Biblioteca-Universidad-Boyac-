package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Multa;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class MultaDAO {

    private static final String SELECT_BASE =
            "SELECT m.*, CONCAT(u.nombres,' ',u.apellidos) AS nombre_usuario, " +
                    "l.titulo AS titulo_libro " +
                    "FROM multa m " +
                    "JOIN prestamo p ON m.id_prestamo = p.id_prestamo " +
                    "JOIN usuario u  ON p.id_usuario  = u.id_usuario " +
                    "JOIN libro l    ON p.id_libro    = l.id_libro ";

    public List<Multa> listarTodos() throws SQLException {
        List<Multa> lista = new ArrayList<>();
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(SELECT_BASE + "ORDER BY m.fecha_generacion DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public List<Multa> listarPendientes() throws SQLException {
        List<Multa> lista = new ArrayList<>();
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(SELECT_BASE + "WHERE m.estado='PENDIENTE' ORDER BY m.fecha_generacion DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Multa buscarPorId(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(SELECT_BASE + "WHERE m.id_multa=?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapear(rs);
            }
        }
        return null;
    }

    public boolean insertar(Multa m) throws SQLException {
        String sql = "INSERT INTO multa(id_prestamo, monto, fecha_generacion, estado) VALUES(?,?,?,?)";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, m.getIdPrestamo());
            ps.setDouble(2, m.getMonto());
            ps.setDate(3, m.getFechaGeneracion() != null
                    ? Date.valueOf(m.getFechaGeneracion()) : Date.valueOf(LocalDate.now()));
            ps.setString(4, m.getEstado() != null ? m.getEstado() : "PENDIENTE");
            return ps.executeUpdate() > 0;
        }
    }

    public boolean pagarMulta(int id) throws SQLException {
        String sql = "UPDATE multa SET estado='PAGADA', fecha_pago=? WHERE id_multa=?";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(LocalDate.now()));
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("DELETE FROM multa WHERE id_multa=?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    public int contarPendientes() throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement("SELECT COUNT(*) FROM multa WHERE estado='PENDIENTE'");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // ✅ Método movido DENTRO de la clase
    public List<Multa> listarPorUsuario(int idUsuario) throws SQLException {
        List<Multa> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE p.id_usuario=? ORDER BY m.fecha_generacion DESC";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) lista.add(mapear(rs));
            }
        }
        return lista;
    }

    /** Verifica si un usuario tiene multas pendientes sin pagar */
    public boolean tieneMultasPendientes(int idUsuario) throws SQLException {
        String sql = "SELECT COUNT(*) FROM multa m " +
                     "JOIN prestamo p ON m.id_prestamo = p.id_prestamo " +
                     "WHERE p.id_usuario = ? AND m.estado = 'PENDIENTE'";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /** Obtiene el total de multas pendientes de un usuario */
    public double totalMultasPendientes(int idUsuario) throws SQLException {
        String sql = "SELECT COALESCE(SUM(m.monto), 0) FROM multa m " +
                     "JOIN prestamo p ON m.id_prestamo = p.id_prestamo " +
                     "WHERE p.id_usuario = ? AND m.estado = 'PENDIENTE'";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getDouble(1) : 0;
            }
        }
    }

    /** Actualiza la tarifa diaria en la tabla configuracion_multa */
    public void actualizarTarifa(double nuevaTarifa) throws SQLException {
        String sql = "UPDATE configuracion_multa SET tarifa_diaria=?, actualizado_en=NOW() WHERE id=1";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setDouble(1, nuevaTarifa);
            ps.executeUpdate();
        }
    }

    /** Obtiene la tarifa diaria actual desde la tabla configuracion_multa */
    public double obtenerTarifaActual() throws SQLException {
        String sql = "SELECT tarifa_diaria FROM configuracion_multa LIMIT 1";
        try (Connection cn = ConexionDB.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 500.0;
        }
    }

    /** Llama al stored procedure sp_generar_multas_automaticas */
    public void generarMultasAutomaticas() throws SQLException {
        try (Connection cn = ConexionDB.obtenerConexion();
             java.sql.CallableStatement cs = cn.prepareCall("{CALL sp_generar_multas_automaticas()}")) {
            cs.execute();
        }
    }

    private Multa mapear(ResultSet rs) throws SQLException {
        Multa m = new Multa();
        m.setIdMulta(rs.getInt("id_multa"));
        m.setIdPrestamo(rs.getInt("id_prestamo"));
        m.setMonto(rs.getDouble("monto"));
        m.setEstado(rs.getString("estado"));
        Date fg = rs.getDate("fecha_generacion");
        if (fg != null) m.setFechaGeneracion(fg.toLocalDate());
        Date fp = rs.getDate("fecha_pago");
        if (fp != null) m.setFechaPago(fp.toLocalDate());
        try { m.setNombreUsuario(rs.getString("nombre_usuario")); } catch (SQLException ignored) {}
        try { m.setTituloLibro(rs.getString("titulo_libro")); } catch (SQLException ignored) {}
        return m;
    }
}