package ribera.servei;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import ribera.model.Rol;
import ribera.model.Usuari;

import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

/**
 * Coneix els administradors. De moment no estan a la base de dades: vénen de la variable
 * RIBERA_ADMINS, i per a afegir-ne o llevar-ne cal canviar-la i reiniciar l'API.
 *
 * Format: usuari:contrasenya:ROL[:id], separats per «;». L'id és el del municipi (AJUNTAMENT)
 * o el de l'entitat (ENTITAT); PLATAFORMA no en porta. Per exemple:
 *   admin:clau1:PLATAFORMA;sueca:clau2:AJUNTAMENT:12;creuroja:clau3:ENTITAT:5
 * L'usuari i la contrasenya no poden contindre «:» ni «;».
 */
@Service
public class UsuariServei implements UserDetailsService {

    private final Map<String, Usuari> usuaris = new HashMap<>();
    private final Map<String, String> contrasenyesXifrades = new HashMap<>();

    public UsuariServei(@Value("${ribera.admins}") String configuracio, PasswordEncoder xifrador) {
        for (String entrada : configuracio.split(";")) {
            if (entrada.isBlank()) {
                continue;
            }
            String[] parts = entrada.trim().split(":");
            if (parts.length < 3 || parts.length > 4) {
                throw new IllegalStateException("RIBERA_ADMINS: cada administrador ha de ser usuari:contrasenya:ROL[:id]");
            }
            String nom = parts[0].trim();
            Rol rol = llegeixRol(nom, parts[2].trim());
            Long id = llegeixId(nom, rol, parts.length == 4 ? parts[3].trim() : null);
            Long municipiId = rol == Rol.AJUNTAMENT ? id : null;
            Long entitatId = rol == Rol.ENTITAT ? id : null;
            usuaris.put(nom, new Usuari(nom, rol, municipiId, entitatId));
            contrasenyesXifrades.put(nom, xifrador.encode(parts[1]));
        }
    }

    private static Rol llegeixRol(String nom, String text) {
        try {
            return Rol.valueOf(text.toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new IllegalStateException("RIBERA_ADMINS: el rol de «" + nom + "» ha de ser PLATAFORMA, AJUNTAMENT o ENTITAT");
        }
    }

    private static Long llegeixId(String nom, Rol rol, String text) {
        if (rol == Rol.PLATAFORMA) {
            return null;
        }
        try {
            return Long.valueOf(text);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("RIBERA_ADMINS: «" + nom + "» necessita l'id del seu municipi o de la seua entitat");
        }
    }

    /** L'administrador amb eixe nom; el controlador només el demana si ja ha iniciat sessió. */
    public Usuari perNom(String nom) {
        Usuari usuari = usuaris.get(nom);
        if (usuari == null) {
            throw new NoTrobatException("L'usuari no existeix");
        }
        return usuari;
    }

    /** Spring Security el crida en cada inici de sessió per comprovar la contrasenya. */
    @Override
    public UserDetails loadUserByUsername(String nom) {
        Usuari usuari = usuaris.get(nom);
        if (usuari == null) {
            throw new UsernameNotFoundException("Usuari desconegut");
        }
        return User.withUsername(nom)
                .password(contrasenyesXifrades.get(nom))
                .roles(usuari.rol().name())
                .build();
    }
}