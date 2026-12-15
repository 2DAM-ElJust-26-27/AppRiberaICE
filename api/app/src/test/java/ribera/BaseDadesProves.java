package ribera;

import ribera.repositori.Jdbc;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.List;

/**
 * Connexió directa a la BD de proves (sense Spring), per a preparar dades i comprovar-les.
 * Obri i tanca una connexió a cada consulta: a les proves la comoditat compta més que la velocitat.
 */
public class BaseDadesProves {

    private final String url;
    private final String usuari;
    private final String contrasenya;

    public BaseDadesProves(String url, String usuari, String contrasenya) {
        this.url = url;
        this.usuari = usuari;
        this.contrasenya = contrasenya;
    }

    public String url() {
        return url;
    }

    public Connection connecta() throws SQLException {
        return DriverManager.getConnection(url, usuari, contrasenya);
    }

    public <T> List<T> llista(String sql, Jdbc.Mapejador<T> mapejador, Object... parametres) throws SQLException {
        try (Connection c = connecta()) {
            return Jdbc.llista(c, sql, mapejador, parametres);
        }
    }

    public <T> T una(String sql, Jdbc.Mapejador<T> mapejador, Object... parametres) throws SQLException {
        try (Connection c = connecta()) {
            return Jdbc.una(c, sql, mapejador, parametres);
        }
    }
}
