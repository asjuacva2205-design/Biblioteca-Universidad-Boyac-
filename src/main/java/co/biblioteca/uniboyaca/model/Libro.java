package co.biblioteca.uniboyaca.model;

public class Libro {
    private int    idLibro;
    private String titulo;
    private String isbn;
    private int    anioPublicacion;
    private int    numeroPaginas;
    private int    idEditorial;
    private int    idCategoria;
    private boolean disponible;
    private String  descripcion;
    private String  portadaUrl;
    // Campos JOIN
    private String nombreEditorial;
    private String nombreCategoria;
    private String autores;

    public Libro() {}

    public int    getIdLibro()                    { return idLibro; }
    public void   setIdLibro(int v)               { idLibro = v; }
    public String getTitulo()                     { return titulo; }
    public void   setTitulo(String v)             { titulo = v; }
    public String getIsbn()                       { return isbn; }
    public void   setIsbn(String v)               { isbn = v; }
    public int    getAnioPublicacion()             { return anioPublicacion; }
    public void   setAnioPublicacion(int v)        { anioPublicacion = v; }
    public int    getNumeroPaginas()               { return numeroPaginas; }
    public void   setNumeroPaginas(int v)          { numeroPaginas = v; }
    public int    getIdEditorial()                 { return idEditorial; }
    public void   setIdEditorial(int v)            { idEditorial = v; }
    public int    getIdCategoria()                 { return idCategoria; }
    public void   setIdCategoria(int v)            { idCategoria = v; }
    public boolean isDisponible()                  { return disponible; }
    public void   setDisponible(boolean v)         { disponible = v; }
    public String getDescripcion()                 { return descripcion; }
    public void   setDescripcion(String v)         { descripcion = v; }
    public String getPortadaUrl()                  { return portadaUrl; }
    public void   setPortadaUrl(String v)          { portadaUrl = v; }
    public String getNombreEditorial()             { return nombreEditorial; }
    public void   setNombreEditorial(String v)     { nombreEditorial = v; }
    public String getNombreCategoria()             { return nombreCategoria; }
    public void   setNombreCategoria(String v)     { nombreCategoria = v; }
    public String getAutores()                     { return autores; }
    public void   setAutores(String v)             { autores = v; }

    public String getDisponibleTexto() { return disponible ? "Disponible" : "Prestado"; }
}
