package ribera.repositori;

import ribera.model.Entitat;
import ribera.model.Referencia;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.BaseDades.llarg;

/** Consultes SQL de les entitats. */
public class EntitatRepositori {

    private static final String SELECT_ENTITAT = """
            SELECT e.id, codi_origen('entitat', e.id) AS codi, e.nom, e.sector, e.adreca, e.codi_postal,
                   fj.id AS forma_id, fj.nom AS forma_nom,
                   m.id  AS municipi_id, m.nom AS municipi_nom
              FROM entitat e
              LEFT JOIN forma_juridica fj ON fj.id = e.forma_juridica_id
              LEFT JOIN municipi m ON m.id = e.municipi_id
            """;

    private final BaseDades bd;

    public EntitatRepositori(BaseDades bd) {
        this.bd = bd;
    }

    public List<Entitat> totes() throws SQLException {
        return bd.llista(SELECT_ENTITAT + " ORDER BY e.nom", EntitatRepositori::entitat);
    }

    /** Una entitat o null si no existeix. */
    public Entitat perId(long id) throws SQLException {
        return bd.una(SELECT_ENTITAT + " WHERE e.id = ?", EntitatRepositori::entitat, id);
    }

    /** Serveis que presta l'entitat. */
    public List<Referencia> serveis(long entitatId) throws SQLException {
        return bd.llista("""
                SELECT s.id, s.nom FROM prestacio p
                  JOIN servei s ON s.id = p.servei_id
                 WHERE p.entitat_id = ? ORDER BY s.nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                entitatId);
    }

    /** Centres dels quals és titular o gestora. */
    public List<Referencia> centres(long entitatId) throws SQLException {
        return bd.llista("""
                SELECT id, nom FROM centre
                 WHERE titular_id = ? OR gestor_id = ? ORDER BY nom""",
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
                null, null, null, null);
    }
}
