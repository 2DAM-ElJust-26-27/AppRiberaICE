package ribera.repositori;

import org.springframework.stereotype.Repository;
import ribera.model.Referencia;
import ribera.model.Vacant;
import ribera.model.peticio.VacantDades;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import static ribera.repositori.Jdbc.llarg;

/** SQL de les vacants d'ocupació. */
@Repository
public class VacantRepositori {

    private static final String SELECT_VACANT = """
            SELECT v.id, v.titol, v.descripcio, v.places, v.contacte, v.data_limit::text AS data_limit, v.actiu,
                   cat.id AS categoria_id, cat.nom AS categoria_nom,
                   m.id AS municipi_id, m.nom AS municipi_nom,
                   e.id AS entitat_id, e.nom AS entitat_nom,
                   ce.id AS centre_id, ce.nom AS centre_nom
              FROM vacant v
              JOIN categoria_ocupacio cat ON cat.id = v.categoria_id
              JOIN municipi m ON m.id = v.municipi_id
              LEFT JOIN entitat e ON e.id = v.entitat_id
              LEFT JOIN centre ce ON ce.id = v.centre_id
            """;

    /** Condició de les vacants que pot veure un buscador: actives, no caducades i d'una entitat i centre actius. */
    private static final String VISIBLE = """
             v.actiu AND (v.data_limit IS NULL OR v.data_limit >= current_date)
             AND (v.entitat_id IS NULL OR actiu('entitat', v.entitat_id))
             AND (v.centre_id IS NULL OR actiu('centre', v.centre_id))""";

    /** Vacants visibles per als buscadors, amb els filtres de Kevin (null = qualsevol). */
    public List<Vacant> visibles(Connection c, Long municipiId, Long categoriaId) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_VACANT).append(" WHERE ").append(VISIBLE);
        List<Object> parametres = new ArrayList<>();
        if (municipiId != null) {
            sql.append(" AND v.municipi_id = ?");
            parametres.add(municipiId);
        }
        if (categoriaId != null) {
            sql.append(" AND v.categoria_id = ?");
            parametres.add(categoriaId);
        }
        sql.append(" ORDER BY v.publicada_el DESC, v.id DESC");
        return Jdbc.llista(c, sql.toString(), VacantRepositori::publica, parametres.toArray());
    }

    public Vacant visible(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_VACANT + " WHERE v.id = ? AND " + VISIBLE, VacantRepositori::publica, id);
    }

    // ------------------------------------------------------------------ administració

    /** Totes (plataforma). */
    public List<Vacant> totes(Connection c) throws SQLException {
        return Jdbc.llista(c, SELECT_VACANT + " ORDER BY v.publicada_el DESC, v.id DESC", VacantRepositori::admin);
    }

    /** Les d'una entitat. */
    public List<Vacant> delEntitat(Connection c, long entitatId) throws SQLException {
        return Jdbc.llista(c, SELECT_VACANT + " WHERE v.entitat_id = ? ORDER BY v.publicada_el DESC, v.id DESC",
                VacantRepositori::admin, entitatId);
    }

    /** Les que ha publicat l'ajuntament d'un municipi (sense entitat). */
    public List<Vacant> delAjuntament(Connection c, long municipiId) throws SQLException {
        return Jdbc.llista(c, SELECT_VACANT
                        + " WHERE v.entitat_id IS NULL AND v.municipi_id = ? ORDER BY v.publicada_el DESC, v.id DESC",
                VacantRepositori::admin, municipiId);
    }

    public Vacant perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_VACANT + " WHERE v.id = ?", VacantRepositori::admin, id);
    }

    public long insereix(Connection c, VacantDades d, long publicadaPer) throws SQLException {
        return Jdbc.una(c, """
                INSERT INTO vacant (titol, descripcio, categoria_id, municipi_id, entitat_id, centre_id, places,
                                    contacte, data_limit, publicada_per)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?::date, ?) RETURNING id""",
                rs -> rs.getLong(1), d.titol(), d.descripcio(), d.categoriaId(), d.municipiId(), d.entitatId(),
                d.centreId(), d.places(), d.contacte(), d.dataLimit(), publicadaPer);
    }

    public void actualitza(Connection c, long id, VacantDades d) throws SQLException {
        Jdbc.executa(c, """
                UPDATE vacant SET titol = ?, descripcio = ?, categoria_id = ?, municipi_id = ?, entitat_id = ?,
                       centre_id = ?, places = ?, contacte = ?, data_limit = ?::date
                 WHERE id = ?""",
                d.titol(), d.descripcio(), d.categoriaId(), d.municipiId(), d.entitatId(), d.centreId(),
                d.places(), d.contacte(), d.dataLimit(), id);
    }

    public void activa(Connection c, long id, boolean actiu) throws SQLException {
        Jdbc.executa(c, "UPDATE vacant SET actiu = ? WHERE id = ?", actiu, id);
    }

    public int esborra(Connection c, long id) throws SQLException {
        return Jdbc.executa(c, "DELETE FROM vacant WHERE id = ?", id);
    }

    private static Vacant admin(ResultSet rs) throws SQLException {
        return new Vacant(
                rs.getLong("id"),
                rs.getString("titol"),
                rs.getString("descripcio"),
                Referencia.perId(rs.getLong("categoria_id"), rs.getString("categoria_nom")),
                Referencia.perId(rs.getLong("municipi_id"), rs.getString("municipi_nom")),
                Referencia.perId(llarg(rs, "entitat_id"), rs.getString("entitat_nom")),
                Referencia.perId(llarg(rs, "centre_id"), rs.getString("centre_nom")),
                (Integer) rs.getObject("places"),
                rs.getString("contacte"),
                rs.getString("data_limit"),
                rs.getBoolean("actiu"));
    }

    /** Per als buscadors: sense l'estat (sempre és activa). */
    private static Vacant publica(ResultSet rs) throws SQLException {
        Vacant v = admin(rs);
        return new Vacant(v.id(), v.titol(), v.descripcio(), v.categoria(), v.municipi(), v.entitat(), v.centre(),
                v.places(), v.contacte(), v.dataLimit(), null);
    }
}
