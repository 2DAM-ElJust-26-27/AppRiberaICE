package ribera.repositori;

import org.springframework.stereotype.Repository;

import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.model.Referencia;

import java.sql.ResultSet;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import static ribera.repositori.Jdbc.decimal;
import static ribera.repositori.Jdbc.llarg;

/** Consultes SQL dels centres. Cada fila es converteix en un objecte Centre. */
@Repository
public class CentreRepositori {

    private static final String SELECT_CENTRE = """
            SELECT c.id, codi_origen('centre', c.id) AS codi, c.nom, c.adreca, c.codi_postal,
                   c.latitud::float8 AS latitud, c.longitud::float8 AS longitud, c.precisio_punt,
                   tc.id AS tipus_id, tc.nom AS tipus_nom,
                   m.id  AS municipi_id, m.nom AS municipi_nom,
                   t.id  AS titular_id, t.nom AS titular_nom,
                   g.id  AS gestor_id, g.nom AS gestor_nom
              FROM centre c
              LEFT JOIN tipus_centre tc ON tc.id = c.tipus_centre_id
              LEFT JOIN municipi m ON m.id = c.municipi_id
              LEFT JOIN entitat t ON t.id = c.titular_id
              LEFT JOIN entitat g ON g.id = c.gestor_id
            """;

    /**
     * Centres que complixen tots els filtres que no són null.
     * Servei i col·lectiu es comproven per la mateixa prestació: centre ← prestacio_centre → prestacio → servei.
     */
    public List<Centre> tots(Connection c, Filtre f) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_CENTRE).append(" WHERE TRUE");
        List<Object> parametres = new ArrayList<>();

        if (f.municipiId() != null) {
            sql.append(" AND c.municipi_id = ?");
            parametres.add(f.municipiId());
        }
        if (f.tipusCentreId() != null) {
            sql.append(" AND c.tipus_centre_id = ?");
            parametres.add(f.tipusCentreId());
        }
        if (f.serveiId() != null || f.collectiuId() != null) {
            sql.append(" ").append("""
                     AND EXISTS (SELECT 1
                                   FROM prestacio_centre pc
                                   JOIN prestacio p ON p.id = pc.prestacio_id
                                   LEFT JOIN servei_collectiu sc ON sc.servei_id = p.servei_id
                                  WHERE pc.centre_id = c.id""");
            if (f.serveiId() != null) {
                sql.append(" AND p.servei_id = ?");
                parametres.add(f.serveiId());
            }
            if (f.collectiuId() != null) {
                sql.append(" AND sc.collectiu_id = ?");
                parametres.add(f.collectiuId());
            }
            sql.append(")");
        }
        sql.append(" ORDER BY c.nom");
        return Jdbc.llista(c, sql.toString(), CentreRepositori::centre, parametres.toArray());
    }

    /** Un centre o null si no existeix. */
    public Centre perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_CENTRE + " WHERE c.id = ?", CentreRepositori::centre, id);
    }

    /** Serveis que es fan al centre (a través de les prestacions). */
    public List<Referencia> serveis(Connection c, long centreId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT DISTINCT s.id, s.nom
                  FROM servei s
                  JOIN prestacio p ON p.servei_id = s.id
                  JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                 WHERE pc.centre_id = ?
                 ORDER BY s.nom""",
                rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")),
                centreId);
    }

    /** Converteix la fila actual en un Centre (sense contactes, horaris ni serveis). */
    private static Centre centre(ResultSet rs) throws SQLException {
        return new Centre(
                rs.getLong("id"),
                rs.getString("codi"),
                rs.getString("nom"),
                Referencia.perId(llarg(rs, "tipus_id"), rs.getString("tipus_nom")),
                Referencia.perId(llarg(rs, "titular_id"), rs.getString("titular_nom")),
                Referencia.perId(llarg(rs, "gestor_id"), rs.getString("gestor_nom")),
                rs.getString("adreca"),
                Referencia.perId(llarg(rs, "municipi_id"), rs.getString("municipi_nom")),
                rs.getString("codi_postal"),
                decimal(rs, "latitud"),
                decimal(rs, "longitud"),
                rs.getString("precisio_punt"),
                null, null, null);
    }
}
