package ribera.servei;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.model.peticio.UsuariDades;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/** Gestió d'usuaris i rols. Només l'admin de plataforma. */
@Service
public class UsuariServei {

    private final DataSource dades;
    private final UsuariRepositori usuaris;
    private final PasswordEncoder xifrador;

    public UsuariServei(DataSource dades, UsuariRepositori usuaris, PasswordEncoder xifrador) {
        this.dades = dades;
        this.usuaris = usuaris;
        this.xifrador = xifrador;
    }

    public List<Usuari> llista(long adminId) throws SQLException {
        try (Connection c = dades.getConnection()) {
            Ambit.exigix(Ambit.usuari(c, usuaris, adminId), Rol.ADMIN_PLATAFORMA);
            return usuaris.tots(c);
        }
    }

    public Usuari crea(long adminId, UsuariDades d) throws SQLException {
        Netes n = valida(d);
        Validacio.contrasenya(d.contrasenya());
        String hash = xifrador.encode(d.contrasenya());
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, adminId), Rol.ADMIN_PLATAFORMA);
            if (usuaris.perCorreu(c, n.correu()) != null) {
                throw new ConflicteException("Ja hi ha un compte amb aquest correu");
            }
            long id = usuaris.insereix(c, n.nom(), n.correu(), hash, n.rol(), n.municipiId(), n.entitatId(), n.actiu());
            return usuaris.perId(c, id);
        });
    }

    public Usuari actualitza(long adminId, long id, UsuariDades d) throws SQLException {
        Validacio.id(id);
        Netes n = valida(d);
        boolean canviaContrasenya = d.contrasenya() != null && !d.contrasenya().isEmpty();
        if (canviaContrasenya) Validacio.contrasenya(d.contrasenya());
        String hash = canviaContrasenya ? xifrador.encode(d.contrasenya()) : null;
        return Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, adminId), Rol.ADMIN_PLATAFORMA);
            if (usuaris.perId(c, id) == null) throw new NoTrobatException("No existix cap usuari amb l'id " + id);
            Usuari ambCorreu = usuaris.perCorreu(c, n.correu());
            if (ambCorreu != null && ambCorreu.id() != id) {
                throw new ConflicteException("Ja hi ha un compte amb aquest correu");
            }
            // Ningú es pot llevar a si mateix el rol de plataforma ni desactivar-se (es quedaria sense administrador)
            if (id == adminId && (n.rol() != Rol.ADMIN_PLATAFORMA || !n.actiu())) {
                throw new ConflicteException("No pots canviar el teu rol ni desactivar el teu compte");
            }
            usuaris.actualitza(c, id, n.nom(), n.correu(), n.rol(), n.municipiId(), n.entitatId(), n.actiu());
            if (hash != null) usuaris.canviaHash(c, id, hash);
            return usuaris.perId(c, id);
        });
    }

    public void esborra(long adminId, long id) throws SQLException {
        Validacio.id(id);
        Transaccio.executa(dades, c -> {
            Ambit.exigix(Ambit.usuari(c, usuaris, adminId), Rol.ADMIN_PLATAFORMA);
            if (id == adminId) throw new ConflicteException("No pots esborrar el teu propi compte");
            if (usuaris.esborra(c, id) == 0) throw new NoTrobatException("No existix cap usuari amb l'id " + id);
            return null;
        });
    }

    /** Dades ja comprovades: el municipi i l'entitat només es guarden si el rol els fa servir. */
    private record Netes(String nom, String correu, Rol rol, Long municipiId, Long entitatId, boolean actiu) {
    }

    private static Netes valida(UsuariDades d) {
        if (d == null) throw new ParametreInvalidException("Falten les dades de l'usuari");
        String nom = Validacio.obligatori(d.nom(), "nom", 150);
        String correu = Validacio.correu(d.correu());
        Rol rol;
        try {
            rol = Rol.de(d.rol());
        } catch (IllegalArgumentException e) {
            throw new ParametreInvalidException("Rol desconegut: " + d.rol());
        }
        Long municipi = rol == Rol.ADMIN_AJUNTAMENT ? d.municipiId() : null;
        Long entitat = rol == Rol.ADMIN_ENTITAT ? d.entitatId() : null;
        if (rol == Rol.ADMIN_AJUNTAMENT && municipi == null) {
            throw new ParametreInvalidException("L'admin d'ajuntament necessita un municipi");
        }
        if (rol == Rol.ADMIN_ENTITAT && entitat == null) {
            throw new ParametreInvalidException("L'admin d'entitat necessita una entitat");
        }
        Validacio.idOpcional(municipi);
        Validacio.idOpcional(entitat);
        return new Netes(nom, correu, rol, municipi, entitat, d.actiu() == null || d.actiu());
    }
}
