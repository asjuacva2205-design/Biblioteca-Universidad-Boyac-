package co.biblioteca.uniboyaca.model;

public class Usuario {
    private int    idUsuario;
    private String documento;
    private String nombres;
    private String apellidos;
    private String email;
    private String telefono;
    private String tipoUsuario;  // ESTUDIANTE | DOCENTE | ADMIN
    private String estado;       // ACTIVO | INACTIVO
    private String password;

    public Usuario() {}

    public String getNombreCompleto() { return nombres + " " + apellidos; }
    public boolean esAdmin()          { return "ADMIN".equalsIgnoreCase(tipoUsuario); }

    public int    getIdUsuario()            { return idUsuario; }
    public void   setIdUsuario(int v)       { idUsuario = v; }
    public String getDocumento()            { return documento; }
    public void   setDocumento(String v)    { documento = v; }
    public String getNombres()              { return nombres; }
    public void   setNombres(String v)      { nombres = v; }
    public String getApellidos()            { return apellidos; }
    public void   setApellidos(String v)    { apellidos = v; }
    public String getEmail()                { return email; }
    public void   setEmail(String v)        { email = v; }
    public String getTelefono()             { return telefono; }
    public void   setTelefono(String v)     { telefono = v; }
    public String getTipoUsuario()          { return tipoUsuario; }
    public void   setTipoUsuario(String v)  { tipoUsuario = v; }
    public String getEstado()               { return estado; }
    public void   setEstado(String v)       { estado = v; }
    public String getPassword()             { return password; }
    public void   setPassword(String v)     { password = v; }
}
