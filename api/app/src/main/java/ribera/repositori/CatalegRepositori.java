package ribera.repositori;

import org.springframework.stereotype.Repository;
import ribera.model.Referencia;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/** Llistes curtes (id i nom) per als desplegables dels formularis. */
@Repository
public class CatalegRepositori {

    public List<Referencia> municipis(Connection c) throws SQLException {
        return llista(c, "SELECT id, nom FROM municipi ORDER BY nom");
    }

    public List<Referencia> tipusCentre(Connection c) throws SQLException {
        return llista(c, "SELECT id, nom FROM tipus_centre ORDER BY nom");
    }

    public List<Referencia> formesJuridiques(Connection c) throws SQLException {
        return llista(c, "SELECT id, nom FROM forma_juridica ORDER BY nom");
    }

    public List<Referencia> collectius(Connection c) throws SQLException {
        return llista(c, "SELECT id, nom FROM collectiu ORDER BY nom");
    }

    public List<Referencia> categoriesOcupacio(Connection c) throws SQLException {
        return llista(c, "SELECT id, nom FROM categoria_ocupacio ORDER BY nom");
    }

    /** Un id de municipi pel nom (per als usuaris de demostració). */
    public Long municipiPerNom(Connection c, String nom) throws SQLException {
        return Jdbc.una(c, "SELECT id FROM municipi WHERE nom = ? ORDER BY id LIMIT 1", rs -> rs.getLong(1), nom);
    }

    private static List<Referencia> llista(Connection c, String sql) throws SQLException {
        return Jdbc.llista(c, sql, rs -> Referencia.perId(rs.getLong("id"), rs.getString("nom")));
    }
}
