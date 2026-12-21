package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Centre;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.model.Vacant;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.VacantDades;
import ribera.repositori.CentreRepositori;
import ribera.repositori.UsuariRepositori;
import ribera.repositori.VacantRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Objects;

/**
 * Vacants des de l'administració:
 *   - ajuntament: les seues (sense entitat, sempre al seu municipi);
 *   - entitat: les de la seua entitat (el centre, si n'hi ha, ha de ser seu);
 *   - plataforma: totes.
 */
@Service
public class AdminVacantServei {

    private static final Rol[] ROLS = {Rol.ADMIN_PLATAFORMA, Rol.ADMIN_AJUNTAMENT, Rol.ADMIN_ENTITAT};

    private final DataSource dades;
    private final VacantRepositori vacants;
    private final CentreRepositori centres;
    private final UsuariRepositori usuaris;

    public AdminVacantServei(DataSource dades, VacantRepositori vacants, CentreRepositori centres,
                             UsuariRepositori usuaris) {
        this.dades = dades;
        this.vacants = vacants;
        this.centres = centres;
        this.usuaris = usuaris;
    }

    public List<Vacant> llista(long usuariId) throws SQLException {
        try (Connection c = dades.getConnection()) {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            return switch (u.rol()) {
                case ADMIN_AJUNTAMENT -> vacants.delAjuntament(c, Ambit.municipi(u));
                case ADMIN_ENTITAT -> vacants.delEntitat(c, Ambit.entitat(u));
                default -> vacants.totes(c);
            };
        }
    }

    public Vacant crea(long usuariId, VacantDades peticio) throws SQLException {
        VacantDades d = Validacio.vacant(peticio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            long id = vacants.insereix(c, ajusta(c, u, d), usuariId);
            return vacants.perId(c, id);
        });
    }

    public Vacant actualitza(long usuariId, long id, VacantDades peticio) throws SQLException {
        Validacio.id(id);
        VacantDades d = Validacio.vacant(peticio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            comprovaPropia(u, vacants.perId(c, id), id);
            vacants.actualitza(c, id, ajusta(c, u, d));
            return vacants.perId(c, id);
        });
    }

    public Vacant activa(long usuariId, long id, Activacio activacio) throws SQLException {
        Validacio.id(id);
        boolean actiu = Validacio.activacio(activacio);
        return Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            comprovaPropia(u, vacants.perId(c, id), id);
            vacants.activa(c, id, actiu);
            return vacants.perId(c, id);
        });
    }

    public void esborra(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        Transaccio.executa(dades, c -> {
            Usuari u = Ambit.usuari(c, usuaris, usuariId);
            Ambit.exigix(u, ROLS);
            comprovaPropia(u, vacants.perId(c, id), id);
            vacants.esborra(c, id);
            return null;
        });
    }

    private static void comprovaPropia(Usuari u, Vacant v, long id) {
        if (v == null) throw new NoTrobatException("No existix cap vacant amb l'id " + id);
        boolean propia = switch (u.rol()) {
            case ADMIN_PLATAFORMA -> true;
            case ADMIN_AJUNTAMENT -> v.entitat() == null && Objects.equals(v.municipi().id(), Ambit.municipi(u));
            case ADMIN_ENTITAT -> v.entitat() != null && Objects.equals(v.entitat().id(), Ambit.entitat(u));
            case BUSCADOR_OCUPACIO -> false;
        };
        if (!propia) throw new SensePermisException("Aquesta vacant no és del teu àmbit");
    }

    /** El que pot guardar cada rol. Si hi ha centre i falta el municipi, es pren el del centre. */
    private VacantDades ajusta(Connection c, Usuari u, VacantDades d) throws SQLException {
        Centre centre = null;
        if (d.centreId() != null) {
            centre = centres.perIdAdmin(c, d.centreId());
            if (centre == null) throw new ParametreInvalidException("No existix el centre " + d.centreId());
        }
        Long municipi = d.municipiId() != null ? d.municipiId()
                : centre != null && centre.municipi() != null ? centre.municipi().id() : null;
        switch (u.rol()) {
            case ADMIN_AJUNTAMENT -> {
                long propi = Ambit.municipi(u);
                if (municipi != null && municipi != propi) {
                    throw new SensePermisException("Només pots publicar vacants del teu municipi");
                }
                if (centre != null && (centre.municipi() == null || centre.municipi().id() != propi)) {
                    throw new SensePermisException("El centre ha de ser del teu municipi");
                }
                return d.amb(propi, null);
            }
            case ADMIN_ENTITAT -> {
                long propia = Ambit.entitat(u);
                if (centre != null && !Ambit.centreVisible(u, centre)) {
                    throw new SensePermisException("El centre ha de ser de la teua entitat");
                }
                if (municipi == null) throw new ParametreInvalidException("El camp «municipi» és obligatori");
                return d.amb(municipi, propia);
            }
            default -> {
                if (municipi == null) throw new ParametreInvalidException("El camp «municipi» és obligatori");
                return d.amb(municipi, d.entitatId());
            }
        }
    }
}
