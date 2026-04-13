package co.biblioteca.uniboyaca.model;

public class Categoria {
    private int    idCategoria;
    private String nombre;
    private String descripcion;

    public Categoria() {}
    public int    getIdCategoria()        { return idCategoria; }
    public void   setIdCategoria(int v)   { idCategoria = v; }
    public String getNombre()             { return nombre; }
    public void   setNombre(String v)     { nombre = v; }
    public String getDescripcion()        { return descripcion; }
    public void   setDescripcion(String v){ descripcion = v; }
}
