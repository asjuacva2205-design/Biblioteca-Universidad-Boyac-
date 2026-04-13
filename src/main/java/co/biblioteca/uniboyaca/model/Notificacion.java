package co.biblioteca.uniboyaca.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Notificacion {
    private int           idNotificacion;
    private int           idPrestamo;
    private int           idUsuario;
    private String        mensaje;
    private boolean       leida;
    private LocalDateTime fechaCreacion;
    // JOIN
    private String nombreUsuario;
    private String tituloLibro;
    private String tipoUsuario;

    public Notificacion() {}

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    public String getFechaStr() { return fechaCreacion!=null?fechaCreacion.format(FMT):""; }

    public int           getIdNotificacion()               { return idNotificacion; }
    public void          setIdNotificacion(int v)          { idNotificacion=v; }
    public int           getIdPrestamo()                   { return idPrestamo; }
    public void          setIdPrestamo(int v)              { idPrestamo=v; }
    public int           getIdUsuario()                    { return idUsuario; }
    public void          setIdUsuario(int v)               { idUsuario=v; }
    public String        getMensaje()                      { return mensaje; }
    public void          setMensaje(String v)              { mensaje=v; }
    public boolean       isLeida()                         { return leida; }
    public void          setLeida(boolean v)               { leida=v; }
    public LocalDateTime getFechaCreacion()                { return fechaCreacion; }
    public void          setFechaCreacion(LocalDateTime v) { fechaCreacion=v; }
    public String        getNombreUsuario()                { return nombreUsuario; }
    public void          setNombreUsuario(String v)        { nombreUsuario=v; }
    public String        getTituloLibro()                  { return tituloLibro; }
    public void          setTituloLibro(String v)          { tituloLibro=v; }
    public String        getTipoUsuario()                  { return tipoUsuario; }
    public void          setTipoUsuario(String v)          { tipoUsuario=v; }
}
