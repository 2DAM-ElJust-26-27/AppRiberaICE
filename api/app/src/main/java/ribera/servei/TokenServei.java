package ribera.servei;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import ribera.model.Usuari;

import java.time.Duration;
import java.time.Instant;

/**
 * Crea el token (JWT) que l'app envia a cada petició d'administració:
 *   Authorization: Bearer <token>
 * Porta l'id de l'usuari (sub) i el rol, i caduca al cap de RIBERA_JWT_HORES hores.
 */
@Service
public class TokenServei {

    private final JwtEncoder codificador;
    private final Duration durada;

    public TokenServei(JwtEncoder codificador, @Value("${ribera.jwt.hores}") long hores) {
        this.codificador = codificador;
        this.durada = Duration.ofHours(hores);
    }

    public String per(Usuari u) {
        Instant ara = Instant.now();
        JwtClaimsSet dades = JwtClaimsSet.builder()
                .issuer("ribera-api")
                .subject(String.valueOf(u.id()))
                .issuedAt(ara)
                .expiresAt(ara.plus(durada))
                .claim("rol", u.rol().name())
                .claim("nom", u.nom())
                .build();
        JwsHeader capcalera = JwsHeader.with(MacAlgorithm.HS256).build();
        return codificador.encode(JwtEncoderParameters.from(capcalera, dades)).getTokenValue();
    }
}
