package co.biblioteca.uniboyaca.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;


public class ConexionDB {

    private static final String HOST    = "localhost";
    private static final String PUERTO  = "3306";
    private static final String BASE    = "bibliotecauniregionalboy";
    private static final String USUARIO = "root";
    private static final String CLAVE   = "";  // <-- cambia si tienes password

    private static final String URL =
        "jdbc:mysql://" + HOST + ":" + PUERTO + "/" + BASE
        + "?useSSL=false"
        + "&allowPublicKeyRetrieval=true"
        + "&serverTimezone=America/Bogota"
        + "&characterEncoding=UTF-8"
        + "&useUnicode=true";

    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(DRIVER);
            System.out.println("[ConexionDB] Driver MySQL registrado OK");
        } catch (ClassNotFoundException e) {
            System.err.println("[ConexionDB] ERROR: driver no encontrado. Verifica mysql-connector en pom.xml");
            throw new ExceptionInInitializerError(e);
        }
    }

    public static Connection obtenerConexion() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, CLAVE);
    }

    public static boolean probarConexion() {
        try (Connection c = obtenerConexion()) {
            System.out.println("[ConexionDB] Conexion exitosa a: " + BASE);
            return true;
        } catch (Exception e) {
            System.err.println("[ConexionDB] FALLO: " + e.getMessage());
            return false;
        }
    }

    private ConexionDB() {}
}
