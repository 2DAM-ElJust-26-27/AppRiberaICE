package ribera.repositori;

import org.springframework.stereotype.Repository;

import ribera.model.Filtre;
import ribera.model.Prestacio;
import ribera.model.Referencia;
import ribera.model.Servei;

import java.sql.ResultSet;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Consultes SQL dels serveis. */
@Repository
public class ServeiRepositori {

    private static final String SELECT_SERVEI = """
            SELECT s.id, codi_origen('servei', s.id) AS codi, s.nom, s.descripcio, s.modalitat_codi,
                   s.via_acces, s.cobertura, s.observacions
              FROM servei s
            """;

    /**
     * Serveis que complixen tots els filtres que no són null.
     * Municipi i tipus de lloc han de ser del MATEIX centre on es presta el servei
     * (servei → prestació → prestacio_centre → centre). Ubicació no és cobertura.
     */
    public List<Servei> tots(Connection c, Filtre f) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_SERVEI).append(" WHERE TRUE");
        List<Object> parametres = new ArrayList<>();

        if (f.collectiuId() != null) {
            sql.append(" AND EXISTS (SELECT 1 FROM servei_collectiu sc WHERE sc.servei_id = s.id AND sc.collectiu_id = ?)");
            parametres.add(f.collectiuId());
        }
        if (f.municipiId() != null || f.tipusCentreId() != null) {
            sql.append(" ").append("""
                     AND EXISTS (SELECT 1
                                   FROM prestacio p
                                   JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                                   JOIN centre c ON c.id = pc.centre_id
                                  WHERE p.servei_id = s.id""");
            if (f.municipiId() != null) {
                sql.append(" AND c.municipi_id = ?");
                parametres.add(f.municipiId());
            }
            if (f.tipusCentreId() != null) {
                sql.append(" AND c.tipus_centre_id = ?");
                parametres.add(f.tipusCentreId());
            }
            sql.append(")");
        }
        sql.append(" ORDER BY s.nom");
        return Jdbc.llista(c, sql.toString(), ServeiRepositori::servei, parametres.toArray());
    }

    /** Un servei o null si no existeix. */
    public Servei perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_SERVEI + " WHERE s.id = ?", ServeiRepositori::servei, id);
    }

    public List<Referencia> collectius(Connection c, long serveiId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT co.id, co.nom FROM servei_collectiu sc
                  JOIN collectiu co ON co.id = sc.collectiu_id
                 WHERE sc.servei_id = ? ORDER BY co.nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                serveiId);
    }

    // ---------- Per a la llista: una sola consulta per a tots els serveis, agrupada per servei

    /** id del servei → col·lectius als quals s'adreça. */
    public Map<Long, List<Referencia>> collectiusPerServei(Connection c) throws SQLException {
        return agrupa(c, """
                SELECT sc.servei_id, co.id, co.nom FROM servei_collectiu sc
                  JOIN collectiu co ON co.id = sc.collectiu_id
                 ORDER BY co.nom""");
    }

    /** id del servei → municipis dels centres on es presta. */
    public Map<Long, List<Referencia>> municipisPerServei(Connection c) throws SQLException {
        return agrupa(c, """
                SELECT DISTINCT p.servei_id, m.id, m.nom FROM prestacio p
                  JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                  JOIN centre c ON c.id = pc.centre_id
                  JOIN municipi m ON m.id = c.municipi_id
                 ORDER BY m.nom""");
    }

    /** id del servei → tipus dels centres on es presta. */
    public Map<Long, List<Referencia>> tipusCentrePerServei(Connection c) throws SQLException {
        return agrupa(c, """
                SELECT DISTINCT p.servei_id, tc.id, tc.nom FROM prestacio p
                  JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                  JOIN centre c ON c.id = pc.centre_id
                  JOIN tipus_centre tc ON tc.id = c.tipus_centre_id
                 ORDER BY tc.nom""");
    }

    // ---------- Per a la fitxa

    /** Qui presta el servei i en quins centres. */
    public List<Prestacio> prestacions(Connection c, long serveiId) throws SQLException {
        record Fila(long prestacioId, Referencia entitat) { }
        List<Fila> files = Jdbc.llista(c, """
                SELECT p.id AS prestacio_id, e.id, e.nom FROM prestacio p
                  JOIN entitat e ON e.id = p.entitat_id
                 WHERE p.servei_id = ? ORDER BY e.nom""",
                rs -> new Fila(rs.getLong("prestacio_id"), Referencia.perId(rs.getLong("id"), rs.getString("nom"))),
                serveiId);

        List<Prestacio> prestacions = new ArrayList<>();
        for (Fila fila : files) {
            List<Referencia> centres = Jdbc.llista(c, """
                    SELECT c.id, c.nom FROM prestacio_centre pc
                      JOIN centre c ON c.id = pc.centre_id
                     WHERE pc.prestacio_id = ? ORDER BY c.nom""",
                    rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                    fila.prestacioId());
            prestacions.add(new Prestacio(fila.entitat(), centres));
        }
        return prestacions;
    }

    // ---------- ajudes

    private static Servei servei(ResultSet rs) throws SQLException {
        return new Servei(
                rs.getLong("id"),
                rs.getString("codi"),
                rs.getString("nom"),
                rs.getString("descripcio"),
                rs.getString("modalitat_codi"),
                rs.getString("via_acces"),
                rs.getString("cobertura"),
                rs.getString("observacions"),
                null, null, null, null, null, null);
    }

    /** Executa una consulta de tres columnes (servei_id, id, nom) i l'agrupa per servei. */
    private Map<Long, List<Referencia>> agrupa(Connection c, String sql) throws SQLException {
        record Fila(long serveiId, Referencia referencia) { }
        Map<Long, List<Referencia>> resultat = new HashMap<>();
        for (Fila f : Jdbc.llista(c, sql, rs -> new Fila(rs.getLong(1), Referencia.perId(rs.getLong(2), rs.getString(3))))) {
            resultat.computeIfAbsent(f.serveiId(), k -> new ArrayList<>()).add(f.referencia());
        }
        return resultat;
    }
}
