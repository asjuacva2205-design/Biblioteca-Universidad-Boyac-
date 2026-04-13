package co.biblioteca.uniboyaca.dao;

import co.biblioteca.uniboyaca.model.Prestamo;
import co.biblioteca.uniboyaca.util.ConexionDB;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PrestamoDAO {

    private static final String SELECT_BASE =
        "SELECT p.*, l.titulo AS titulo_libro, l.isbn AS isbn_libro, " +
        "CONCAT(u.nombres,' ',u.apellidos) AS nombre_usuario, " +
        "u.documento AS documento_usuario, " +
        "COALESCE(m.monto,0) AS multa_monto " +
        "FROM prestamo p " +
        "JOIN libro l ON p.id_libro=l.id_libro " +
        "JOIN usuario u ON p.id_usuario=u.id_usuario " +
        "LEFT JOIN multa m ON m.id_prestamo=p.id_prestamo ";

    public List<Prestamo> listarTodos() throws SQLException {
        List<Prestamo> lista = new ArrayList<>();
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(SELECT_BASE+"ORDER BY p.fecha_prestamo DESC");
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    /** Solo préstamos de estudiantes (para docentes y admin) */
    public List<Prestamo> listarDeEstudiantes() throws SQLException {
        List<Prestamo> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE u.tipo_usuario='ESTUDIANTE' ORDER BY p.fecha_prestamo DESC";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql);
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    /** Préstamos de un usuario específico */
    public List<Prestamo> listarPorUsuario(int idUsuario) throws SQLException {
        List<Prestamo> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE p.id_usuario=? ORDER BY p.fecha_prestamo DESC";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,idUsuario);
            try(ResultSet rs=ps.executeQuery()){ while(rs.next()) lista.add(mapear(rs)); }
        }
        return lista;
    }

    /** Solicitudes pendientes de aprobación */
    public List<Prestamo> listarPendientes() throws SQLException {
        List<Prestamo> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE p.estado_solicitud='PENDIENTE' ORDER BY p.fecha_prestamo DESC";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql);
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public List<Prestamo> listarActivos() throws SQLException {
        List<Prestamo> lista = new ArrayList<>();
        String sql = SELECT_BASE + "WHERE p.estado='ACTIVO' AND p.estado_solicitud='APROBADO' ORDER BY p.fecha_devolucion_esperada ASC";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql);
            ResultSet rs=ps.executeQuery()){
            while(rs.next()) lista.add(mapear(rs));
        }
        return lista;
    }

    public Prestamo buscarPorId(int id) throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(SELECT_BASE+"WHERE p.id_prestamo=?")){
            ps.setInt(1,id);
            try(ResultSet rs=ps.executeQuery()){ if(rs.next()) return mapear(rs); }
        }
        return null;
    }

    /** Verifica si un usuario ya tiene un préstamo pendiente o activo sin devolver */
    public boolean tienePrestamoActivo(int idUsuario) throws SQLException {
        String sql = "SELECT COUNT(*) FROM prestamo WHERE id_usuario=? AND estado!='DEVUELTO' AND estado_solicitud!='RECHAZADO'";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,idUsuario);
            try(ResultSet rs=ps.executeQuery()){ return rs.next() && rs.getInt(1)>0; }
        }
    }

    /** Inserta solicitud en estado PENDIENTE */
    public boolean insertar(Prestamo p) throws SQLException {
        String sql="INSERT INTO prestamo(id_libro,id_usuario,fecha_prestamo,fecha_devolucion_esperada,estado,estado_solicitud) VALUES(?,?,?,?,'ACTIVO','PENDIENTE')";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,p.getIdLibro());
            ps.setInt(2,p.getIdUsuario());
            ps.setDate(3,Date.valueOf(p.getFechaPrestamo()));
            ps.setDate(4,Date.valueOf(p.getFechaDevolucionEsperada()));
            return ps.executeUpdate()>0;
        }
    }

    /** Aprobar solicitud y marcar libro como no disponible */
    public boolean aprobar(int id) throws SQLException {
        String sql="UPDATE prestamo SET estado_solicitud='APROBADO' WHERE id_prestamo=?";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,id);
            int f=ps.executeUpdate();
            if(f>0){
                // marcar libro como no disponible
                try(PreparedStatement ps2=cn.prepareStatement(
                    "UPDATE libro SET disponible=FALSE WHERE id_libro=(SELECT id_libro FROM prestamo WHERE id_prestamo=?)")){
                    ps2.setInt(1,id); ps2.executeUpdate();
                }
            }
            return f>0;
        }
    }

    /** Rechazar solicitud */
    public boolean rechazar(int id) throws SQLException {
        String sql="UPDATE prestamo SET estado_solicitud='RECHAZADO' WHERE id_prestamo=?";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setInt(1,id);
            return ps.executeUpdate()>0;
        }
    }

    public boolean registrarDevolucion(int id, String fechaReal) throws SQLException {
        String sql="UPDATE prestamo SET fecha_devolucion_real=?,estado='DEVUELTO' WHERE id_prestamo=?";
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement(sql)){
            ps.setDate(1,Date.valueOf(fechaReal));
            ps.setInt(2,id);
            return ps.executeUpdate()>0;
        }
    }

    public boolean eliminar(int id) throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("DELETE FROM prestamo WHERE id_prestamo=?")){
            ps.setInt(1,id); return ps.executeUpdate()>0;
        }
    }

    public int contarActivos() throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("SELECT COUNT(*) FROM prestamo WHERE estado='ACTIVO' AND estado_solicitud='APROBADO'");
            ResultSet rs=ps.executeQuery()){
            return rs.next()?rs.getInt(1):0;
        }
    }

    public int contarPendientes() throws SQLException {
        try(Connection cn=ConexionDB.obtenerConexion();
            PreparedStatement ps=cn.prepareStatement("SELECT COUNT(*) FROM prestamo WHERE estado_solicitud='PENDIENTE'");
            ResultSet rs=ps.executeQuery()){
            return rs.next()?rs.getInt(1):0;
        }
    }

    private Prestamo mapear(ResultSet rs) throws SQLException {
        Prestamo p=new Prestamo();
        p.setIdPrestamo(rs.getInt("id_prestamo"));
        p.setIdLibro(rs.getInt("id_libro"));
        p.setIdUsuario(rs.getInt("id_usuario"));
        p.setEstado(rs.getString("estado"));
        p.setEstadoSolicitud(rs.getString("estado_solicitud"));
        p.setTituloLibro(rs.getString("titulo_libro"));
        p.setIsbnLibro(rs.getString("isbn_libro"));
        p.setNombreUsuario(rs.getString("nombre_usuario"));
        p.setDocumentoUsuario(rs.getString("documento_usuario"));
        p.setMultaMonto(rs.getDouble("multa_monto"));
        Date fp=rs.getDate("fecha_prestamo");   if(fp!=null) p.setFechaPrestamo(fp.toLocalDate());
        Date fe=rs.getDate("fecha_devolucion_esperada"); if(fe!=null) p.setFechaDevolucionEsperada(fe.toLocalDate());
        Date fr=rs.getDate("fecha_devolucion_real");     if(fr!=null) p.setFechaDevolucionReal(fr.toLocalDate());
        return p;
    }
}
