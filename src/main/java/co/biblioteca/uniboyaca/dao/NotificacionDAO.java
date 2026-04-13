package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Notificacion;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NotificacionDAO {

    private static final String SELECT_BASE =
        "SELECT n.*, CONCAT(u.nombres,' ',u.apellidos) AS nombre_usuario, " +
        "u.tipo_usuario, l.titulo AS titulo_libro " +
        "FROM notificacion n " +
        "JOIN usuario u ON n.id_usuario=u.id_usuario " +
        "JOIN prestamo p ON n.id_prestamo=p.id_prestamo " +
        "JOIN libro l ON p.id_libro=l.id_libro ";

    public List<Notificacion> listarNoLeidas() throws SQLException {
        List<Notificacion> lista = new ArrayList<>();
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(SELECT_BASE+"WHERE n.leida=FALSE ORDER BY n.fecha_creacion DESC");
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public List<Notificacion> listarTodas() throws SQLException {
        List<Notificacion> lista = new ArrayList<>();
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(SELECT_BASE+"ORDER BY n.fecha_creacion DESC");
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public int contarNoLeidas() throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("SELECT COUNT(*) FROM notificacion WHERE leida=FALSE");
            ResultSet rs=ps.executeQuery()){
            return rs.next()?rs.getInt(1):0;
        }
    }

    public boolean insertar(int idPrestamo, int idUsuario, String mensaje) throws SQLException {
        String sql="INSERT INTO notificacion(id_prestamo,id_usuario,mensaje) VALUES(?,?,?)";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,idPrestamo); ps.setInt(2,idUsuario); ps.setString(3,mensaje);
            return ps.executeUpdate()>0;
        }
    }

    public boolean marcarLeida(int id) throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("UPDATE notificacion SET leida=TRUE WHERE id_notificacion=?")){
            ps.setInt(1,id); return ps.executeUpdate()>0;
        }
    }

    public boolean marcarTodasLeidas() throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("UPDATE notificacion SET leida=TRUE WHERE leida=FALSE")){
            ps.executeUpdate(); return true;
        }
    }

    private Notificacion mapear(ResultSet rs) throws SQLException {
        Notificacion n=new Notificacion();
        n.setIdNotificacion(rs.getInt("id_notificacion"));
        n.setIdPrestamo(rs.getInt("id_prestamo"));
        n.setIdUsuario(rs.getInt("id_usuario"));
        n.setMensaje(rs.getString("mensaje"));
        n.setLeida(rs.getBoolean("leida"));
        Timestamp ts=rs.getTimestamp("fecha_creacion");
        if(ts!=null) n.setFechaCreacion(ts.toLocalDateTime());
        try{ n.setNombreUsuario(rs.getString("nombre_usuario")); }catch(SQLException ignored){}
        try{ n.setTituloLibro(rs.getString("titulo_libro")); }catch(SQLException ignored){}
        try{ n.setTipoUsuario(rs.getString("tipo_usuario")); }catch(SQLException ignored){}
        return n;
    }
}
