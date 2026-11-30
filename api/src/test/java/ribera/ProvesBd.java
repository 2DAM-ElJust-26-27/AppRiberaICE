package ribera;

import ribera.importador.Importador;
import ribera.repositori.BaseDades;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import static org.junit.jupiter.api.Assumptions.assumeTrue;

/**
 * Base de dades de proves. Les proves amb BD només s'executen si hi ha BD_PROVES_URL:
 *   BD_PROVES_URL=jdbc:postgresql://localhost:5432/ribera_proves mvn test
 * ATENCIÓ: esborra i torna a crear les taules d'aquesta base de dades.
 */
public final class ProvesBd {

    public static final Path DADES = Path.of("../dades/sprint-1");
    public static final Path COMPLEMENTS = Path.of("../dades/complements");

    private ProvesBd() {
    }

    /** Taules buides i acabades de crear. */
    public static BaseDades buida() throws Exception {
        String url = System.getenv("BD_PROVES_URL");
        assumeTrue(url != null && !url.isBlank(), "BD_PROVES_URL no definida");
        BaseDades bd = new BaseDades(url, "ribera", "ribera");
        try (Connection c = bd.connecta()) {
            c.createStatement().execute("DROP SCHEMA public CASCADE; CREATE SCHEMA public;");
            c.createStatement().execute(Files.readString(Path.of("../bd/01-esquema.sql")));
        }
        return bd;
    }

    /** Taules noves amb les dades del sprint importades una vegada. */
    public static BaseDades ambDades() throws Exception {
        BaseDades bd = buida();
        importa(bd, DADES);
        return bd;
    }

    public static void importa(BaseDades bd, Path dades) throws Exception {
        try (Connection c = bd.connecta()) {
            new Importador(c, dades, COMPLEMENTS).importa();
        }
    }

    // ---------- consultes d'ajuda per a les proves

    public static long compta(BaseDades bd, String taula) throws SQLException {
        return bd.una("SELECT count(*) FROM " + taula, rs -> rs.getLong(1));
    }

    /** Id generat per a un codi d'origen (CEN05, SER12...). */
    public static long idDe(BaseDades bd, String tipus, String codi) throws SQLException {
        return bd.una("SELECT registre_id FROM identitat_importacio WHERE tipus_registre = ? AND codi_origen = ?",
                rs -> rs.getLong(1), tipus, codi);
    }

    /** Id d'un catàleg pel seu codi (COL_SMG, TC04...). */
    public static long idCataleg(BaseDades bd, String taula, String codi) throws SQLException {
        return bd.una("SELECT id FROM " + taula + " WHERE codi = ?", rs -> rs.getLong(1), codi);
    }

    public static long idMunicipi(BaseDades bd, String nom) throws SQLException {
        return bd.una("SELECT id FROM municipi WHERE nom = ?", rs -> rs.getLong(1), nom);
    }

    public static List<String> textos(BaseDades bd, String sql, Object... parametres) throws SQLException {
        return bd.llista(sql, rs -> rs.getString(1), parametres);
    }
}
