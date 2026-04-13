package co.biblioteca.uniboyaca.model;

import java.sql.Date;

public class Autor {
    private int    idAutor;
    private String nombres;
    private String apellidos;
    private String nacionalidad;
    private Date   fechaNacimiento;

    public Autor() {}

    public String getNombreCompleto() { return nombres + " " + apellidos; }

    public int    getIdAutor()              { return idAutor; }
    public void   setIdAutor(int v)         { idAutor = v; }
    public String getNombres()              { return nombres; }
    public void   setNombres(String v)      { nombres = v; }
    public String getApellidos()            { return apellidos; }
    public void   setApellidos(String v)    { apellidos = v; }
    public String getNacionalidad()         { return nacionalidad; }
    public void   setNacionalidad(String v) { nacionalidad = v; }
    public Date   getFechaNacimiento()      { return fechaNacimiento; }
    public void   setFechaNacimiento(Date v){ fechaNacimiento = v; }
}
