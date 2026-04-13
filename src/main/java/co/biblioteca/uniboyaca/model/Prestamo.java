package co.biblioteca.uniboyaca.model;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Prestamo {
    private int       idPrestamo;
    private int       idLibro;
    private int       idUsuario;
    private LocalDate fechaPrestamo;
    private LocalDate fechaDevolucionEsperada;
    private LocalDate fechaDevolucionReal;
    private String    estado;
    private String    estadoSolicitud;  // PENDIENTE | APROBADO | RECHAZADO
    private String    tituloLibro;
    private String    isbnLibro;
    private String    nombreUsuario;
    private String    documentoUsuario;
    private double    multaMonto;

    public Prestamo() {}

    public boolean isVencido()   { return "ACTIVO".equals(estado) && "APROBADO".equals(estadoSolicitud) && fechaDevolucionEsperada!=null && LocalDate.now().isAfter(fechaDevolucionEsperada); }
    public boolean isPendiente() { return "PENDIENTE".equalsIgnoreCase(estadoSolicitud); }
    public boolean isAprobado()  { return "APROBADO".equalsIgnoreCase(estadoSolicitud); }
    public boolean isRechazado() { return "RECHAZADO".equalsIgnoreCase(estadoSolicitud); }

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    public String getFechaPrestamoStr()    { return fechaPrestamo           !=null?fechaPrestamo.format(FMT):""; }
    public String getFechaDevEsperadaStr() { return fechaDevolucionEsperada !=null?fechaDevolucionEsperada.format(FMT):""; }
    public String getFechaDevRealStr()     { return fechaDevolucionReal      !=null?fechaDevolucionReal.format(FMT):"—"; }
    
    // Nuevo: calcular dias restantes o vencidos
    public long getDiasRestantes() {
        if (fechaDevolucionEsperada == null) return 0;
        return java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(), fechaDevolucionEsperada);
    }
    
    public long getDiasTranscurridos() {
        if (fechaPrestamo == null) return 0;
        return java.time.temporal.ChronoUnit.DAYS.between(fechaPrestamo, LocalDate.now());
    }
    
    public long getDiasTotalesPrestamo() {
        if (fechaPrestamo == null || fechaDevolucionEsperada == null) return 0;
        return java.time.temporal.ChronoUnit.DAYS.between(fechaPrestamo, fechaDevolucionEsperada);
    }

    public int       getIdPrestamo()                        { return idPrestamo; }
    public void      setIdPrestamo(int v)                   { idPrestamo=v; }
    public int       getIdLibro()                           { return idLibro; }
    public void      setIdLibro(int v)                      { idLibro=v; }
    public int       getIdUsuario()                         { return idUsuario; }
    public void      setIdUsuario(int v)                    { idUsuario=v; }
    public LocalDate getFechaPrestamo()                     { return fechaPrestamo; }
    public void      setFechaPrestamo(LocalDate v)          { fechaPrestamo=v; }
    public LocalDate getFechaDevolucionEsperada()           { return fechaDevolucionEsperada; }
    public void      setFechaDevolucionEsperada(LocalDate v){ fechaDevolucionEsperada=v; }
    public LocalDate getFechaDevolucionReal()               { return fechaDevolucionReal; }
    public void      setFechaDevolucionReal(LocalDate v)    { fechaDevolucionReal=v; }
    public String    getEstado()                            { return estado; }
    public void      setEstado(String v)                    { estado=v; }
    public String    getEstadoSolicitud()                   { return estadoSolicitud; }
    public void      setEstadoSolicitud(String v)           { estadoSolicitud=v; }
    public String    getTituloLibro()                       { return tituloLibro; }
    public void      setTituloLibro(String v)               { tituloLibro=v; }
    public String    getIsbnLibro()                         { return isbnLibro; }
    public void      setIsbnLibro(String v)                 { isbnLibro=v; }
    public String    getNombreUsuario()                     { return nombreUsuario; }
    public void      setNombreUsuario(String v)             { nombreUsuario=v; }
    public String    getDocumentoUsuario()                  { return documentoUsuario; }
    public void      setDocumentoUsuario(String v)          { documentoUsuario=v; }
    public double    getMultaMonto()                        { return multaMonto; }
    public void      setMultaMonto(double v)                { multaMonto=v; }
}
