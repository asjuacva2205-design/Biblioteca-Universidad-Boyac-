package co.biblioteca.uniboyaca.model;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Multa {
    private int       idMulta;
    private int       idPrestamo;
    private double    monto;
    private LocalDate fechaGeneracion;
    private LocalDate fechaPago;
    private String    estado;
    // Campos JOIN
    private String nombreUsuario;
    private String tituloLibro;

    public Multa() {}

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public String getFechaGeneracionStr() { return fechaGeneracion != null ? fechaGeneracion.format(FMT) : ""; }
    public String getFechaPagoStr()       { return fechaPago       != null ? fechaPago.format(FMT)       : "—"; }
    public String getMontoFormateado()    { return String.format("$%,.0f", monto); }

    public int       getIdMulta()               { return idMulta; }
    public void      setIdMulta(int v)          { idMulta = v; }
    public int       getIdPrestamo()            { return idPrestamo; }
    public void      setIdPrestamo(int v)       { idPrestamo = v; }
    public double    getMonto()                 { return monto; }
    public void      setMonto(double v)         { monto = v; }
    public LocalDate getFechaGeneracion()       { return fechaGeneracion; }
    public void      setFechaGeneracion(LocalDate v){ fechaGeneracion = v; }
    public LocalDate getFechaPago()             { return fechaPago; }
    public void      setFechaPago(LocalDate v)  { fechaPago = v; }
    public String    getEstado()                { return estado; }
    public void      setEstado(String v)        { estado = v; }
    public String    getNombreUsuario()         { return nombreUsuario; }
    public void      setNombreUsuario(String v) { nombreUsuario = v; }
    public String    getTituloLibro()           { return tituloLibro; }
    public void      setTituloLibro(String v)   { tituloLibro = v; }
}
