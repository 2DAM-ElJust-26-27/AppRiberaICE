package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.PrestacioAdmin;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.model.peticio.PrestacioDades;
import ribera.repositori.PrestacioRepositori;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/** Quins serveis presta una entitat i en quins centres. Plataforma: totes; entitat: la seua. */
@Service
public class PrestacioServei {

    private static final Rol[] ROLS = {Rol.ADMIN_PLATAFORMA, Rol.ADMIN_ENTITAT};

    private final DataSource dades;
    private final PrestacioRepositori prestacions;
    private final UsuariRepositori usuaris;

    public PrestacioServei(DataSource dades, PrestacioRepositori prestacions, UsuariRepositori usuaris) {
        this.dades = dades;
        this.prestacions = prestacions;
        this.usuaris = usuaris;
    }

    public List<PrestacioAdmin> delEntitat(long usuariId, long entitatId) throws SQLException {
        Validacio.id(entitatId);
        try (Connection c = dades.getConnection()) {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            Ambit.entitatPropia(u, entitatId);
            return prestacions.delEntitat(c, entitatId);
        }
    }

    public PrestacioAdmin crea(long usuariId, long entitatId, PrestacioDades d) throws SQLException {
        Validacio.id(entitatId);
        if (d == null || d.serveiId() == null) throw new ParametreInvalidException("Falta el servei");
        Validacio.id(d.serveiId());
        List<Long> centres = Validacio.ids(d.centreIds());
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            Ambit.entitatPropia(u, entitatId);
            long id = prestacions.insereix(c, d.serveiId(), entitatId);
            prestacions.canviaCentres(c, id, centres);
            return prestacions.perId(c, id);
        });
    }

    public PrestacioAdmin canviaCentres(long usuariId, long id, PrestacioDades d) throws SQLException {
        Validacio.id(id);
        List<Long> centres = Validacio.ids(d == null ? null : d.centreIds());
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            PrestacioAdmin p = existent(c, id);
            Ambit.entitatPropia(u, p.entitat().id());
            prestacions.canviaCentres(c, id, centres);
            return prestacions.perId(c, id);
        });
    }

    public void esborra(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            PrestacioAdmin p = existent(c, id);
            Ambit.entitatPropia(u, p.entitat().id());
            prestacions.esborra(c, id);
            return null;
        });
    }

    private PrestacioAdmin existent(Connection c, long id) throws SQLException {
        PrestacioAdmin p = prestacions.perId(c, id);
        if (p == null) throw new NoTrobatException("No existix cap prestació amb l'id " + id);
        return p;
    }
}
