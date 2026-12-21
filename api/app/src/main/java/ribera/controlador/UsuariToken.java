package ribera.controlador;

import org.springframework.security.oauth2.jwt.Jwt;

/** L'id de l'usuari que porta el token (camp «sub»). Spring ja ha comprovat la firma i la caducitat. */
final class UsuariToken {

    private UsuariToken() {
    }

    static long id(Jwt token) {
        return Long.parseLong(token.getSubject());
    }
}
