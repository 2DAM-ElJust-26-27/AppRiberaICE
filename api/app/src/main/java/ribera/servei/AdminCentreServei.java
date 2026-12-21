package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.CentreDades;
import ribera.repositori.CentreRepositori;
import ribera.repositori.Jdbc;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Objects;

/**
 * Centres des de l'administració:
 *   - plataforma: tots;
 *   - ajuntament: els del seu municipi (i els nous van sempre al seu municipi);
 *   - entitat: els que té o gestiona (els nous tenen l'entitat com a titular si no se n'indica cap).
 */
@Service
public class AdminCentreServei {

    private static final Rol[] ROLS = {Rol.ADMIN_PLATAFORMA, Rol.ADMIN_AJUNTAMENT, Rol.ADMIN_ENTITAT};

    private final DataSource dades;
    private final CentreRepositori centres;
    private final UsuariRepositori usuaris;

    public AdminCentreServei(DataSource dades, CentreRepositori centres, UsuariRepositori usuaris) {
        this.dades = dades;
        this.centres = centres;
        this.usuaris = usuaris;
    }

    public List<Centre> llista(long usuariId) throws SQLException {
        try (Connection c = dades.getConnection()) {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            return switch (u.rol()) {
                case ADMIN_AJUNTAMENT -> centres.tots(c, new Filtre(null, Ambit.municipi(u), null, null), true);
                case ADMIN_ENTITAT -> centres.delEntitat(c, Ambit.entitat(u));
                default -> centres.tots(c, Filtre.cap(), true);
            };
        }
    }

    public Centre crea(long usuariId, CentreDades peticio) throws SQLException {
        CentreDades d = Validacio.centre(peticio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            CentreDades ajustades = ajusta(u, d);
            long id = centres.insereix(c, ajustades);
            return centres.perIdAdmin(c, id);
        });
    }

    public Centre actualitza(long usuariId, long id, CentreDades peticio) throws SQLException {
        Validacio.id(id);
        CentreDades d = Validacio.centre(peticio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            comprovaVisible(u, centres.perIdAdmin(c, id), id);
            centres.actualitza(c, id, ajusta(u, d));
            return centres.perIdAdmin(c, id);
        });
    }

    public void esborra(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            Centre centre = centres.perIdAdmin(c, id);
            comprovaVisible(u, centre, id);
            // Una entitat que només gestiona el centre no el pot fer desaparéixer: és del titular
            if (u.rol() == Rol.ADMIN_ENTITAT
                    && (centre.titular() == null || !Objects.equals(centre.titular().id(), Ambit.entitat(u)))) {
                throw new SensePermisException("Només el titular pot esborrar el centre");
            }
            centres.esborra(c, id);
            return null;
        });
    }

    /** Activa o desactiva el centre (desactivat no ix al mapa ni a Kevin, però no s'esborra). */
    public Centre activa(long usuariId, long id, Activacio activacio) throws SQLException {
        Validacio.id(id);
        boolean actiu = Validacio.activacio(activacio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            comprovaVisible(u, centres.perIdAdmin(c, id), id);
            Jdbc.activa(c, "centre", id, actiu);
            return centres.perIdAdmin(c, id);
        });
    }

    private static void comprovaVisible(Usuari u, Centre centre, long id) {
        if (centre == null) {
            throw new NoTrobatException("No existix cap centre amb l'id " + id);
        }
        if (!Ambit.centreVisible(u, centre)) {
            throw new SensePermisException("Aquest centre no és del teu àmbit");
        }
    }

    /** Les dades que l'usuari pot guardar: no pot traure el centre del seu àmbit. */
    private static CentreDades ajusta(Usuari u, CentreDades d) {
        switch (u.rol()) {
            case ADMIN_AJUNTAMENT -> {
                long municipi = Ambit.municipi(u);
                if (d.municipiId() != null && d.municipiId() != municipi) {
                    throw new SensePermisException("Només pots gestionar centres del teu municipi");
                }
                return d.ambMunicipi(municipi);
            }
            case ADMIN_ENTITAT -> {
                long entitat = Ambit.entitat(u);
                if (d.titularId() == null && d.gestorId() == null) {
                    return d.ambTitular(entitat);
                }
                if (!Objects.equals(d.titularId(), entitat) && !Objects.equals(d.gestorId(), entitat)) {
                    throw new SensePermisException("La teua entitat ha de ser titular o gestora del centre");
                }
                return d;
            }
            default -> {
                return d;
            }
        }
    }
}
