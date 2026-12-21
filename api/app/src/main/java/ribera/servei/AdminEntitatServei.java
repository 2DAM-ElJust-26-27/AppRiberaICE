package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Entitat;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.EntitatDades;
import ribera.repositori.EntitatRepositori;
import ribera.repositori.Jdbc;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/**
 * Entitats des de l'administració:
 *   - plataforma: les crea, modifica i esborra totes;
 *   - entitat: només veu i modifica la seua (no en crea ni n'esborra).
 */
@Service
public class AdminEntitatServei {

    private final DataSource dades;
    private final EntitatRepositori entitats;
    private final UsuariRepositori usuaris;

    public AdminEntitatServei(DataSource dades, EntitatRepositori entitats, UsuariRepositori usuaris) {
        this.dades = dades;
        this.entitats = entitats;
        this.usuaris = usuaris;
    }

    public List<Entitat> llista(long usuariId) throws SQLException {
        try (Connection c = dades.getConnection()) {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, Rol.ADMIN_PLATAFORMA, Rol.ADMIN_ENTITAT);
            if (u.rol() == Rol.ADMIN_ENTITAT) {
                return List.of(entitats.perIdAdmin(c, Ambit.entitat(u)));
            }
            return entitats.totesAdmin(c);
        }
    }

    public Entitat crea(long usuariId, EntitatDades peticio) throws SQLException {
        EntitatDades d = Validacio.entitat(peticio);
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            return entitats.perIdAdmin(c, entitats.insereix(c, d));
        });
    }

    public Entitat actualitza(long usuariId, long id, EntitatDades peticio) throws SQLException {
        Validacio.id(id);
        EntitatDades d = Validacio.entitat(peticio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, Rol.ADMIN_PLATAFORMA, Rol.ADMIN_ENTITAT);
            Ambit.entitatPropia(u, id);
            if (entitats.perIdAdmin(c, id) == null) throw new NoTrobatException("No existix cap entitat amb l'id " + id);
            entitats.actualitza(c, id, d);
            return entitats.perIdAdmin(c, id);
        });
    }

    /** Plataforma: qualsevol entitat; admin d'entitat: la seua. */
    public Entitat activa(long usuariId, long id, Activacio activacio) throws SQLException {
        Validacio.id(id);
        boolean actiu = Validacio.activacio(activacio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, Rol.ADMIN_PLATAFORMA, Rol.ADMIN_ENTITAT);
            Ambit.entitatPropia(u, id);
            if (entitats.perIdAdmin(c, id) == null) throw new NoTrobatException("No existix cap entitat amb l'id " + id);
            Jdbc.activa(c, "entitat", id, actiu);
            return entitats.perIdAdmin(c, id);
        });
    }

    public void esborra(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        try {
            Transaccio.executa(dades, c -> {
                Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
                if (entitats.esborra(c, id) == 0) throw new NoTrobatException("No existix cap entitat amb l'id " + id);
                return null;
            });
        } catch (ConflicteException e) {
            throw new ConflicteException(
                    "No es pot esborrar l'entitat: encara té centres, serveis prestats o usuaris. Lleva'ls primer");
        }
    }
}
