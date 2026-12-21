package ribera.repositori;

import org.springframework.stereotype.Repository;
import ribera.model.PrestacioAdmin;
import ribera.model.Referencia;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Prestacions (entitat presta servei) i els centres on es fan, per a l'administració. */
@Repository
public class PrestacioRepositori {

    public List<PrestacioAdmin> delEntitat(Connection c, long entitatId) throws SQLException {
        List<PrestacioAdmin> sense = Jdbc.llista(c, """
                SELECT p.id, s.id AS servei_id, s.nom AS servei_nom, e.id AS entitat_id, e.nom AS entitat_nom
                  FROM prestacio p
                  JOIN servei s ON s.id = p.servei_id
                  JOIN entitat e ON e.id = p.entitat_id
                 WHERE p.entitat_id = ?
                 ORDER BY s.nom""",
                rs -> new PrestacioAdmin(rs.getLong("id"),
                        Referencia.perId(rs.getLong("servei_id"), rs.getString("servei_nom")),
                        Referencia.perId(rs.getLong("entitat_id"), rs.getString("entitat_nom")),
                        null),
                entitatId);
        List<PrestacioAdmin> resultat = new ArrayList<>();
        for (PrestacioAdmin p : sense) {
            resultat.add(new PrestacioAdmin(p.id(), p.servei(), p.entitat(), centres(c, p.id())));
        }
        return resultat;
    }

    public PrestacioAdmin perId(Connection c, long id) throws SQLException {
        PrestacioAdmin p = Jdbc.una(c, """
                SELECT p.id, s.id AS servei_id, s.nom AS servei_nom, e.id AS entitat_id, e.nom AS entitat_nom
                  FROM prestacio p
                  JOIN servei s ON s.id = p.servei_id
                  JOIN entitat e ON e.id = p.entitat_id
                 WHERE p.id = ?""",
                rs -> new PrestacioAdmin(rs.getLong("id"),
                        Referencia.perId(rs.getLong("servei_id"), rs.getString("servei_nom")),
                        Referencia.perId(rs.getLong("entitat_id"), rs.getString("entitat_nom")),
                        null),
                id);
        return p == null ? null : new PrestacioAdmin(p.id(), p.servei(), p.entitat(), centres(c, id));
    }

    /** Crea la parella servei–entitat. Si ja existia, torna la que hi havia. */
    public long insereix(Connection c, long serveiId, long entitatId) throws SQLException {
        Long existent = Jdbc.una(c, "SELECT id FROM prestacio WHERE servei_id = ? AND entitat_id = ?",
                rs -> rs.getLong(1), serveiId, entitatId);
        if (existent != null) {
            return existent;
        }
        return Jdbc.una(c, "INSERT INTO prestacio (servei_id, entitat_id) VALUES (?, ?) RETURNING id",
                rs -> rs.getLong(1), serveiId, entitatId);
    }

    /** Substituïx els centres on es fa la prestació. */
    public void canviaCentres(Connection c, long prestacioId, List<Long> centreIds) throws SQLException {
        Jdbc.executa(c, "DELETE FROM prestacio_centre WHERE prestacio_id = ?", prestacioId);
        for (Long centreId : centreIds) {
            Jdbc.executa(c, "INSERT INTO prestacio_centre (prestacio_id, centre_id) VALUES (?, ?)",
                    prestacioId, centreId);
        }
    }

    /** Esborra la prestació (els seus centres i horaris s'esborren en cascada). */
    public int esborra(Connection c, long id) throws SQLException {
        return Jdbc.executa(c, "DELETE FROM prestacio WHERE id = ?", id);
    }

    private static List<Referencia> centres(Connection c, long prestacioId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT ce.id, ce.nom
                  FROM prestacio_centre pc
                  JOIN centre ce ON ce.id = pc.centre_id
                 WHERE pc.prestacio_id = ?
                 ORDER BY ce.nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")), prestacioId);
    }
}
