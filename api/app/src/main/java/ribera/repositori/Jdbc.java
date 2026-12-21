package ribera.repositori;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Ajudes JDBC que comparteixen els repositoris.
 *
 * La connexió NO s'obri ni es tanca ací: la porta el servei (que l'ha demanada al
 * DataSource de Spring) i el repositori només la fa servir. Ací sí que es tanquen
 * la sentència i el ResultSet de cada consulta.
 */
public final class Jdbc {

    private Jdbc() {
    }

    /** Com convertir la fila actual del ResultSet en un objecte. */
    @FunctionalInterface
    public interface Mapejador<T> {
        T mapeja(ResultSet fila) throws SQLException;
    }

    /** Executa un SELECT amb paràmetres (?) i converteix cada fila amb el mapejador. */
    public static <T> List<T> llista(Connection c, String sql, Mapejador<T> mapejador, Object... parametres)
            throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(sql)) {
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
    public static <T> T una(Connection c, String sql, Mapejador<T> mapejador, Object... parametres)
            throws SQLException {
        List<T> files = llista(c, sql, mapejador, parametres);
        return files.isEmpty() ? null : files.get(0);
    }

    /** Executa un INSERT, UPDATE o DELETE amb paràmetres. Torna quantes files ha tocat. */
    public static int executa(Connection c, String sql, Object... parametres) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < parametres.length; i++) {
                ps.setObject(i + 1, parametres[i]);
            }
            return ps.executeUpdate();
        }
    }

    /**
     * Esborra la identitat d'importació d'un registre esborrat des de l'administració. Així, si
     * algun dia es torna a carregar el paquet a la força, l'importador el crea de nou en lloc
     * d'actualitzar un id que ja no existix.
     */
    public static void oblidaImportacio(Connection c, String tipus, long id) throws SQLException {
        executa(c, "DELETE FROM identitat_importacio WHERE tipus_registre = ? AND registre_id = ?", tipus, id);
    }

    /**
     * Activa o desactiva un centre, servei o entitat. Desactivat = hi ha una fila a registre_desactivat
     * (la consulta pública el deixa fora); activat = no n'hi ha.
     */
    public static void activa(Connection c, String tipus, long id, boolean actiu) throws SQLException {
        if (actiu) {
            executa(c, "DELETE FROM registre_desactivat WHERE tipus_registre = ? AND registre_id = ?", tipus, id);
        } else {
            executa(c, """
                    INSERT INTO registre_desactivat (tipus_registre, registre_id) VALUES (?, ?)
                    ON CONFLICT DO NOTHING""", tipus, id);
        }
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
}
