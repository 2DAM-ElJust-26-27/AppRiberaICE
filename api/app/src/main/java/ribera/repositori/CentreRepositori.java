package ribera.repositori;

import org.springframework.stereotype.Repository;

import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.model.Referencia;
import ribera.model.peticio.CentreDades;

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
                   g.id  AS gestor_id, g.nom AS gestor_nom,
                   actiu('centre', c.id) AS actiu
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
        return tots(c, f, false);
    }

    /** Com tots(), però amb inactius = true torna també els desactivats (per a l'administració). */
    public List<Centre> tots(Connection c, Filtre f, boolean inactius) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_CENTRE).append(" WHERE TRUE");
        if (!inactius) {
            sql.append(" AND actiu('centre', c.id)");
        }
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
                                  WHERE pc.centre_id = c.id AND actiu('servei', p.servei_id)""");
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
        return Jdbc.llista(c, sql.toString(), inactius ? CentreRepositori::centreAdmin : CentreRepositori::centre,
                parametres.toArray());
    }

    /** Un centre actiu o null si no existeix (o està desactivat). */
    public Centre perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_CENTRE + " WHERE c.id = ? AND actiu('centre', c.id)", CentreRepositori::centre, id);
    }

    /** Un centre encara que estiga desactivat, amb el seu estat (per a l'administració). */
    public Centre perIdAdmin(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_CENTRE + " WHERE c.id = ?", CentreRepositori::centreAdmin, id);
    }

    /** Serveis que es fan al centre (a través de les prestacions). */
    public List<Referencia> serveis(Connection c, long centreId) throws SQLException {
        return Jdbc.llista(c, """
                SELECT DISTINCT s.id, s.nom
                  FROM servei s
                  JOIN prestacio p ON p.servei_id = s.id
                  JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                 WHERE pc.centre_id = ? AND actiu('servei', s.id)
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
                null, null, null, null);
    }

    /** Com centre(), però amb l'estat actiu/desactivat. */
    private static Centre centreAdmin(ResultSet rs) throws SQLException {
        return centre(rs).ambActiu(rs.getBoolean("actiu"));
    }

    // ------------------------------------------------------------------ administració

    /** Centres que té (titular) o gestiona una entitat. */
    public List<Centre> delEntitat(Connection c, long entitatId) throws SQLException {
        return Jdbc.llista(c, SELECT_CENTRE + " WHERE c.titular_id = ? OR c.gestor_id = ? ORDER BY c.nom",
                CentreRepositori::centreAdmin, entitatId, entitatId);
    }

    public long insereix(Connection c, CentreDades d) throws SQLException {
        return Jdbc.una(c, """
                INSERT INTO centre (nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id,
                                    codi_postal, latitud, longitud, precisio_punt)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id""",
                rs -> rs.getLong(1), d.nom(), d.tipusId(), d.titularId(), d.gestorId(), d.adreca(),
                d.municipiId(), d.codiPostal(), d.latitud(), d.longitud(), d.latitud() == null ? null : "manual");
    }

    /** Substituïx totes les dades editables (un camp null el deixa buit). */
    public void actualitza(Connection c, long id, CentreDades d) throws SQLException {
        Jdbc.executa(c, """
                UPDATE centre SET nom = ?, tipus_centre_id = ?, titular_id = ?, gestor_id = ?, adreca = ?,
                       municipi_id = ?, codi_postal = ?, latitud = ?, longitud = ?,
                       precisio_punt = CASE WHEN ?::numeric IS NULL THEN NULL
                                            WHEN latitud IS DISTINCT FROM ?::numeric
                                              OR longitud IS DISTINCT FROM ?::numeric THEN 'manual'
                                            ELSE precisio_punt END
                 WHERE id = ?""",
                d.nom(), d.tipusId(), d.titularId(), d.gestorId(), d.adreca(), d.municipiId(), d.codiPostal(),
                d.latitud(), d.longitud(), d.latitud(), d.latitud(), d.longitud(), id);
    }

    /**
     * Esborra el centre i tot el que en depén:
     *  - els seus contactes i horaris (en cascada);
     *  - les vacants publicades en aquest centre;
     *  - els enllaços amb les prestacions, i les prestacions que només es feien en aquest centre
     *    (amb els seus horaris). Una prestació que també es fa en altres centres es queda.
     */
    public int esborra(Connection c, long id) throws SQLException {
        List<Long> prestacions = Jdbc.llista(c, "SELECT prestacio_id FROM prestacio_centre WHERE centre_id = ?",
                rs -> rs.getLong(1), id);
        Jdbc.executa(c, "DELETE FROM vacant WHERE centre_id = ?", id);
        Jdbc.executa(c, "DELETE FROM prestacio_centre WHERE centre_id = ?", id);
        for (Long prestacio : prestacions) {
            Jdbc.executa(c, """
                    DELETE FROM prestacio p WHERE p.id = ?
                       AND NOT EXISTS (SELECT 1 FROM prestacio_centre pc WHERE pc.prestacio_id = p.id)""", prestacio);
        }
        Jdbc.oblidaImportacio(c, "centre", id);
        Jdbc.activa(c, "centre", id, true);
        return Jdbc.executa(c, "DELETE FROM centre WHERE id = ?", id);
    }
}
