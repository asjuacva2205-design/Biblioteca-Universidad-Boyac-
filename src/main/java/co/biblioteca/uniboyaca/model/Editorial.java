package co.biblioteca.uniboyaca.model;

public class Editorial {
    private int    idEditorial;
    private String nombre;
    private String pais;
    private String sitioWeb;

    public Editorial() {}
    public int    getIdEditorial()      { return idEditorial; }
    public void   setIdEditorial(int v) { idEditorial = v; }
    public String getNombre()           { return nombre; }
    public void   setNombre(String v)   { nombre = v; }
    public String getPais()             { return pais; }
    public void   setPais(String v)     { pais = v; }
    public String getSitioWeb()         { return sitioWeb; }
    public void   setSitioWeb(String v) { sitioWeb = v; }
}
