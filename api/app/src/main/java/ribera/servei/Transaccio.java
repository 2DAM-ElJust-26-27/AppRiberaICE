package ribera.servei;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * Executa diverses sentències com una sola: o es guarden totes o cap.
 * La connexió ve del pool de Spring i hi torna en acabar.
 */
final class Transaccio {

    /** Codis SQLSTATE de PostgreSQL que són culpa de les dades, no de la BD. */
    private static final String CLAU_FORANA = "23503";
    private static final String VALOR_REPETIT = "23505";

    @FunctionalInterface
    interface Operacio<T> {
        T executa(Connection connexio) throws SQLException;
    }

    private Transaccio() {
    }

    static <T> T executa(DataSource dades, Operacio<T> operacio) throws SQLException {
        try (Connection connexio = dades.getConnection()) {
            connexio.setAutoCommit(false);
            try {
                T resultat = operacio.executa(connexio);
                connexio.commit();
                return resultat;
            } catch (SQLException e) {
                connexio.rollback();
                throw tradueix(e);
            } catch (RuntimeException e) {
                connexio.rollback();
                throw e;
            } finally {
                connexio.setAutoCommit(true);
            }
        }
    }

    /** Una clau forana o un valor únic repetit no és una BD caiguda: és un 409 amb un missatge clar. */
    private static SQLException tradueix(SQLException e) {
        if (CLAU_FORANA.equals(e.getSQLState())) {
            throw new ConflicteException("No es pot fer: hi ha registres relacionats o una referència que no existix");
        }
        if (VALOR_REPETIT.equals(e.getSQLState())) {
            throw new ConflicteException("Ja existix un registre amb aquestes dades");
        }
        return e;
    }
}
