package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Rol;
import ribera.model.Servei;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.ServeiDades;
import ribera.repositori.Jdbc;
import ribera.repositori.ServeiRepositori;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Catàleg de serveis: només l'admin de plataforma el crea, el modifica i l'esborra. */
@Service
public class AdminServeiServei {

    private final DataSource dades;
    private final ServeiRepositori serveis;
    private final UsuariRepositori usuaris;

    public AdminServeiServei(DataSource dades, ServeiRepositori serveis, UsuariRepositori usuaris) {
        this.dades = dades;
        this.serveis = serveis;
        this.usuaris = usuaris;
    }

    /** Tots, també els desactivats. */
    public List<Servei> llista(long usuariId) throws SQLException {
        try (Connection c = dades.getConnection()) {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            List<Servei> resultat = new ArrayList<>();
            for (Servei s : serveis.totsAdmin(c)) {
                resultat.add(s.ambDetall(serveis.collectius(c, s.id()), null, null, null));
            }
            return resultat;
        }
    }

    public Servei fitxa(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        try (Connection c = dades.getConnection()) {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            return fitxa(c, id);
        }
    }

    public Servei activa(long usuariId, long id, Activacio activacio) throws SQLException {
        Validacio.id(id);
        boolean actiu = Validacio.activacio(activacio);
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            fitxa(c, id);
            Jdbc.activa(c, "servei", id, actiu);
            return fitxa(c, id);
        });
    }

    public Servei crea(long usuariId, ServeiDades peticio) throws SQLException {
        ServeiDades d = Validacio.servei(peticio);
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            long id = serveis.insereix(c, d);
            serveis.canviaCollectius(c, id, d.collectiuIds());
            return fitxa(c, id);
        });
    }

    public Servei actualitza(long usuariId, long id, ServeiDades peticio) throws SQLException {
        Validacio.id(id);
        ServeiDades d = Validacio.servei(peticio);
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            fitxa(c, id);
            serveis.actualitza(c, id, d);
            serveis.canviaCollectius(c, id, d.collectiuIds());
            return fitxa(c, id);
        });
    }

    public void esborra(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.ADMIN_PLATAFORMA);
            if (serveis.esborra(c, id) == 0) throw new NoTrobatException("No existix cap servei amb l'id " + id);
            return null;
        });
    }

    /** El servei (també desactivat) amb els seus col·lectius, o 404. */
    private Servei fitxa(Connection c, long id) throws SQLException {
        Servei s = serveis.perIdAdmin(c, id);
        if (s == null) throw new NoTrobatException("No existix cap servei amb l'id " + id);
        return s.ambDetall(serveis.collectius(c, id), null, null, null);
    }
}
