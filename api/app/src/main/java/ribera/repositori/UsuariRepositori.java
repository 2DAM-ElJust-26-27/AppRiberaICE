package ribera.repositori;

import org.springframework.stereotype.Repository;
import ribera.model.Referencia;
import ribera.model.Rol;
import ribera.model.Usuari;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.Jdbc.llarg;

/** SQL de la taula usuari. La contrasenya només ix d'ací com a hash, per a comprovar el login. */
@Repository
public class UsuariRepositori {

    private static final String SELECT_USUARI = """
            SELECT u.id, u.nom, u.correu, u.rol, u.actiu,
                   m.id AS municipi_id, m.nom AS municipi_nom,
                   e.id AS entitat_id, e.nom AS entitat_nom
              FROM usuari u
              LEFT JOIN municipi m ON m.id = u.municipi_id
              LEFT JOIN entitat e ON e.id = u.entitat_id
            """;

    public List<Usuari> tots(Connection c) throws SQLException {
        return Jdbc.llista(c, SELECT_USUARI + " ORDER BY u.rol, lower(u.nom)", UsuariRepositori::usuari);
    }

    public Usuari perId(Connection c, long id) throws SQLException {
        return Jdbc.una(c, SELECT_USUARI + " WHERE u.id = ?", UsuariRepositori::usuari, id);
    }

    public Usuari perCorreu(Connection c, String correu) throws SQLException {
        return Jdbc.una(c, SELECT_USUARI + " WHERE lower(u.correu) = lower(?)", UsuariRepositori::usuari, correu);
    }

    /** Hash BCrypt de la contrasenya, o null si l'usuari no existix. */
    public String hash(Connection c, long id) throws SQLException {
        return Jdbc.una(c, "SELECT contrasenya_hash FROM usuari WHERE id = ?", rs -> rs.getString(1), id);
    }

    public long compta(Connection c) throws SQLException {
        return Jdbc.una(c, "SELECT count(*) FROM usuari", rs -> rs.getLong(1));
    }

    public long insereix(Connection c, String nom, String correu, String hash, Rol rol,
                         Long municipiId, Long entitatId, boolean actiu) throws SQLException {
        return Jdbc.una(c, """
                INSERT INTO usuari (nom, correu, contrasenya_hash, rol, municipi_id, entitat_id, actiu)
                VALUES (?, ?, ?, ?, ?, ?, ?) RETURNING id""",
                rs -> rs.getLong(1), nom, correu, hash, rol.name(), municipiId, entitatId, actiu);
    }

    public void actualitza(Connection c, long id, String nom, String correu, Rol rol,
                           Long municipiId, Long entitatId, boolean actiu) throws SQLException {
        Jdbc.executa(c, """
                UPDATE usuari SET nom = ?, correu = ?, rol = ?, municipi_id = ?, entitat_id = ?, actiu = ?
                 WHERE id = ?""", nom, correu, rol.name(), municipiId, entitatId, actiu, id);
    }

    public void canviaHash(Connection c, long id, String hash) throws SQLException {
        Jdbc.executa(c, "UPDATE usuari SET contrasenya_hash = ? WHERE id = ?", hash, id);
    }

    public int esborra(Connection c, long id) throws SQLException {
        return Jdbc.executa(c, "DELETE FROM usuari WHERE id = ?", id);
    }

    private static Usuari usuari(ResultSet rs) throws SQLException {
        return new Usuari(
                rs.getLong("id"),
                rs.getString("nom"),
                rs.getString("correu"),
                Rol.valueOf(rs.getString("rol")),
                Referencia.perId(llarg(rs, "municipi_id"), rs.getString("municipi_nom")),
                Referencia.perId(llarg(rs, "entitat_id"), rs.getString("entitat_nom")),
                rs.getBoolean("actiu"));
    }
}
