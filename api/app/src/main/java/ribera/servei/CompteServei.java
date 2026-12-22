package ribera.servei;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import ribera.model.Rol;
import ribera.model.Sessio;
import ribera.model.Usuari;
import ribera.model.peticio.CanviContrasenya;
import ribera.model.peticio.Credencials;
import ribera.model.peticio.Registre;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/** Login, registre de buscadors d'ocupació i el compte propi. */
@Service
public class CompteServei {

    private static final String INCORRECTES = "Correu o contrasenya incorrectes";
    private static final int CORREU_MAXIM = 200;   // la mida de la columna

    private final DataSource dades;
    private final UsuariRepositori usuaris;
    private final PasswordEncoder xifrador;
    private final TokenServei tokens;
    private final LimitIntents limit;

    public CompteServei(DataSource dades, UsuariRepositori usuaris, PasswordEncoder xifrador, TokenServei tokens,
                        LimitIntents limit) {
        this.dades = dades;
        this.usuaris = usuaris;
        this.xifrador = xifrador;
        this.tokens = tokens;
        this.limit = limit;
    }

    /** Comprova el correu i la contrasenya. Davant d'un error no diu quin dels dos falla. La IP és per al límit d'intents. */
    public Sessio login(Credencials credencials, String ip) throws SQLException {
        if (credencials == null || credencials.correu() == null || credencials.contrasenya() == null) {
            throw new CredencialsIncorrectesException(INCORRECTES);
        }
        String correu = credencials.correu().trim();
        if (correu.length() > CORREU_MAXIM) {
            throw new CredencialsIncorrectesException(INCORRECTES);
        }
        limit.compta(correu, ip);
        try (Connection connexio = dades.getConnection()) {
            Usuari u = usuaris.perCorreu(connexio, correu);
            if (u == null || !xifrador.matches(credencials.contrasenya(), usuaris.hash(connexio, u.id()))) {
                throw new CredencialsIncorrectesException(INCORRECTES);
            }
            limit.oblida(correu, ip);
            if (!Boolean.TRUE.equals(u.actiu())) {
                throw new CredencialsIncorrectesException("Aquest compte està desactivat");
            }
            return new Sessio(tokens.per(u), u);
        } catch (SQLException e) {
            limit.oblida(correu, ip);   // la BD ha fallat: no és un intent incorrecte
            throw e;
        }
    }

    /** Qualsevol persona es pot registrar, però només com a buscadora d'ocupació. */
    public Sessio registre(Registre r) throws SQLException {
        if (r == null) throw new ParametreInvalidException("Falten les dades del registre");
        String nom = Validacio.obligatori(r.nom(), "nom", 150);
        String correu = Validacio.correu(r.correu());
        Validacio.contrasenya(r.contrasenya());
        String hash = xifrador.encode(r.contrasenya());
        Usuari u = Transaccio.executa(dades, c -> {
            if (usuaris.perCorreu(c, correu) != null) {
                throw new ConflicteException("Ja hi ha un compte amb aquest correu");
            }
            long id = usuaris.insereix(c, nom, correu, hash, Rol.BUSCADOR_OCUPACIO, null, null, true);
            return usuaris.perId(c, id);
        });
        return new Sessio(tokens.per(u), u);
    }

    public Usuari jo(long usuariId) throws SQLException {
        try (Connection connexio = dades.getConnection()) {
            return Ambit.usuari(connexio, usuaris, usuariId);
        }
    }

    public void canviaContrasenya(long usuariId, CanviContrasenya canvi) throws SQLException {
        if (canvi == null || canvi.actual() == null) throw new ParametreInvalidException("Falta la contrasenya actual");
        Validacio.contrasenya(canvi.nova());
        Transaccio.executa(dades, c -> {
            Ambit.usuari(c, usuaris, usuariId);
            if (!xifrador.matches(canvi.actual(), usuaris.hash(c, usuariId))) {
                throw new ParametreInvalidException("La contrasenya actual no és correcta");
            }
            usuaris.canviaHash(c, usuariId, xifrador.encode(canvi.nova()));
            return null;
        });
    }
}
