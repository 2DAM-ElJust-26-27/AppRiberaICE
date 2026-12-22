package ribera.config;

import java.util.Set;

/**
 * Claus i contrasenyes que estan escrites al repositori (docker-compose.yml, variables_entorn.example
 * i la documentació). Qualsevol les pot llegir: si arriben com a configuració, l'API no se'n fia.
 */
final class ValorsPublics {

    private static final Set<String> CLAUS_JWT = Set.of("canvieu-aquesta-clau-de-classe-de-32-caracters");
    private static final Set<String> CONTRASENYES = Set.of("admin1234", "ribera1234");

    private ValorsPublics() {
    }

    static boolean esClauJwt(String clau) {
        return CLAUS_JWT.contains(clau.trim());
    }

    static boolean esContrasenya(String contrasenya) {
        return CONTRASENYES.contains(contrasenya.trim());
    }
}
