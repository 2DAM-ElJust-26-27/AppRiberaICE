package ribera.repositori;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Connexió amb PostgreSQL. Els repositoris li passen l'SQL i com convertir cada fila
 * en una entitat; ací s'obri i es tanca tot (connexió, sentència i ResultSet).
 */
public class BaseDades {

    private final String url;
    private final String usuari;
    private final String contrasenya;

    public BaseDades(String url, String usuari, String contrasenya) {
        this.url = url;
        this.usuari = usuari;
        this.contrasenya = contrasenya;
    }

    /** Dades de connexió de les variables d'entorn (les posa Docker) o, si no n'hi ha, les de localhost. */
    public static BaseDades desDeEntorn() {
        return new BaseDades(
                entorn("BD_URL", "jdbc:postgresql://localhost:5432/ribera"),
                entorn("BD_USUARI", "ribera"),
                entorn("BD_CONTRASENYA", "ribera"));
    }

    public Connection connecta() throws SQLException {
        return DriverManager.getConnection(url, usuari, contrasenya);
    }

    /** Com convertir la fila actual del ResultSet en un objecte. */
    @FunctionalInterface
    public interface Mapejador<T> {
        T mapeja(ResultSet fila) throws SQLException;
    }

    /**
     * Executa un SELECT amb paràmetres (?) i converteix cada fila amb el mapejador.
     * El try-with-resources tanca el ResultSet, la sentència i la connexió encara que hi haja error.
     */
    public <T> List<T> llista(String sql, Mapejador<T> mapejador, Object... parametres) throws SQLException {
        try (Connection c = connecta();
             PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < parametres.length; i++) {
                ps.setObject(i + 1, parametres[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                List<T> resultat = new ArrayList<>();
                while (rs.next()) {
                    resultat.add(mapejador.mapeja(rs));
                }
                return resultat;
            }
        }
    }

    /** Com llista(), però per a una sola fila. Torna null si no n'hi ha cap. */
    public <T> T una(String sql, Mapejador<T> mapejador, Object... parametres) throws SQLException {
        List<T> files = llista(sql, mapejador, parametres);
        return files.isEmpty() ? null : files.get(0);
    }

    // ------------------------------------------------------------------ lectura de columnes que poden ser null

    public static Long llarg(ResultSet rs, String columna) throws SQLException {
        long valor = rs.getLong(columna);
        return rs.wasNull() ? null : valor;
    }

    public static Double decimal(ResultSet rs, String columna) throws SQLException {
        double valor = rs.getDouble(columna);
        return rs.wasNull() ? null : valor;
    }

    private static String entorn(String nom, String perDefecte) {
        String valor = System.getenv(nom);
        return (valor == null || valor.isBlank()) ? perDefecte : valor;
    }
}
