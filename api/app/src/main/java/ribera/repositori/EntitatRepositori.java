package ribera.repositori;

import org.springframework.stereotype.Repository;

import ribera.model.Entitat;
import ribera.model.Referencia;
import ribera.model.peticio.EntitatDades;

import java.sql.ResultSet;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.Jdbc.llarg;

/** Consultes SQL de les entitats. */
@Repository
public class EntitatRepositori {

    private static final String SELECT_ENTITAT = """
            SELECT e.id, codi_origen('entitat', e.id) AS codi, e.nom, e.sector, e.adreca, e.codi_postal,
                   fj.id AS forma_id, fj.nom AS forma_nom,
                   m.id  AS municipi_id, m.nom AS municipi_nom,
                   actiu('entitat', e.id) AS actiu
              FROM entitat e
              LEFT JOIN forma_juridica fj ON fj.id = e.forma_juridica_id
              LEFT JOIN municipi m ON m.id = e.municipi_id
            """;

    public List<Entitat> totes(Connection c) throws SQLException {
        return Jdbc.llista(c, SELECT_ENTITAT + " WHERE actiu('entitat', e.id) ORDER BY e.nom", EntitatRepositori::entitat);
    }

    /** Una entitat activa o null si no existeix (o està desactivada). */
    public Entitat perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_ENTITAT + " WHERE e.id = ? AND actiu('entitat', e.id)", EntitatRepositori::entitat, id);
    }

    /** Totes, també les desactivades, amb el seu estat (per a l'administració). */
    public List<Entitat> totesAdmin(Connection c) throws SQLException {
        return Jdbc.llista(c, SELECT_ENTITAT + " ORDER BY e.nom", EntitatRepositori::entitatAdmin);
    }

    /** Una entitat encara que estiga desactivada, amb el seu estat (per a l'administració). */
    public Entitat perIdAdmin(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_ENTITAT + " WHERE e.id = ?", EntitatRepositori::entitatAdmin, id);
    }

    /** Serveis que presta l'entitat. */
    public List<Referencia> serveis(Connection c, long entitatId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT s.id, s.nom FROM prestacio p
                  JOIN servei s ON s.id = p.servei_id
                 WHERE p.entitat_id = ? AND actiu('servei', s.id) ORDER BY s.nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                entitatId);
    }

    /** Centres dels quals és titular o gestora. */
    public List<Referencia> centres(Connection c, long entitatId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT id, nom FROM centre
                 WHERE (titular_id = ? OR gestor_id = ?) AND actiu('centre', id) ORDER BY nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                entitatId, entitatId);
    }

    private static Entitat entitat(ResultSet rs) throws SQLException {
        return new Entitat(
                rs.getLong("id"),
                rs.getString("codi"),
                rs.getString("nom"),
                Referencia.perId(llarg(rs, "forma_id"), rs.getString("forma_nom")),
                rs.getString("sector"),
                rs.getString("adreca"),
                Referencia.perId(llarg(rs, "municipi_id"), rs.getString("municipi_nom")),
                rs.getString("codi_postal"),
                null, null, null, null, null);
    }

    /** Com entitat(), però amb l'estat actiu/desactivat. */
    private static Entitat entitatAdmin(ResultSet rs) throws SQLException {
        return entitat(rs).ambActiu(rs.getBoolean("actiu"));
    }

    // ------------------------------------------------------------------ administració

    public long insereix(Connection c, EntitatDades d) throws SQLException {
        return Jdbc.una(c, """
                INSERT INTO entitat (nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal)
                VALUES (?, ?, ?, ?, ?, ?) RETURNING id""",
                rs -> rs.getLong(1), d.nom(), d.formaJuridicaId(), d.sector(), d.adreca(), d.municipiId(),
                d.codiPostal());
    }

    public void actualitza(Connection c, long id, EntitatDades d) throws SQLException {
        Jdbc.executa(c, """
                UPDATE entitat SET nom = ?, forma_juridica_id = ?, sector = ?, adreca = ?, municipi_id = ?,
                       codi_postal = ?
                 WHERE id = ?""",
                d.nom(), d.formaJuridicaId(), d.sector(), d.adreca(), d.municipiId(), d.codiPostal(), id);
    }

    /**
     * Esborra l'entitat. Si encara té centres, prestacions o usuaris, PostgreSQL ho impedix
     * (clau forana) i el servei ho convertix en un 409.
     */
    public int esborra(Connection c, long id) throws SQLException {
        Jdbc.oblidaImportacio(c, "entitat", id);
        Jdbc.activa(c, "entitat", id, true);
        return Jdbc.executa(c, "DELETE FROM entitat WHERE id = ?", id);
    }
}
