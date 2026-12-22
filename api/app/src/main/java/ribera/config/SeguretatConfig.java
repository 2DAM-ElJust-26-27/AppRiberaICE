package ribera.config;

import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.AccessDeniedHandler;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import io.swagger.v3.oas.annotations.enums.SecuritySchemeType;
import io.swagger.v3.oas.annotations.security.SecurityScheme;

/**
 * Seguretat de l'API (Spring Security).
 *
 *  - Les rutes públiques (GET /api/centres, /api/serveis...) continuen obertes: l'app de consulta no canvia.
 *  - /api/admin/** demana un token (JWT) i un rol concret. Spring ho comprova abans d'arribar
 *    al controlador; després, cada servei comprova l'àmbit (el municipi o l'entitat de l'usuari).
 *  - Sense sessions al servidor: cada petició porta el seu token (Authorization: Bearer ...).
 *  - Els errors 401 i 403 també ixen en JSON {"error": "..."}, com la resta de l'API.
 */
@Configuration
@SecurityScheme(name = "token", type = SecuritySchemeType.HTTP, scheme = "bearer", bearerFormat = "JWT")
public class SeguretatConfig {

    private static final Logger registre = LoggerFactory.getLogger(SeguretatConfig.class);

    private static final String PLATAFORMA = "ADMIN_PLATAFORMA";
    private static final String AJUNTAMENT = "ADMIN_AJUNTAMENT";
    private static final String ENTITAT = "ADMIN_ENTITAT";
    private static final String BUSCADOR = "BUSCADOR_OCUPACIO";

    @Bean
    public SecurityFilterChain cadena(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())   // sense cookies de sessió: el token no l'envia el navegador sol
                .cors(Customizer.withDefaults())
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(rutes -> rutes
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers("/api/admin/usuaris/**", "/api/admin/serveis/**").hasRole(PLATAFORMA)
                        .requestMatchers("/api/admin/entitats/**", "/api/admin/prestacions/**")
                            .hasAnyRole(PLATAFORMA, ENTITAT)
                        .requestMatchers("/api/admin/centres/**").hasAnyRole(PLATAFORMA, AJUNTAMENT, ENTITAT)
                        .requestMatchers("/api/admin/vacants/**").hasAnyRole(PLATAFORMA, AJUNTAMENT, ENTITAT)
                        .requestMatchers("/api/vacants/**").hasRole(BUSCADOR)
                        .requestMatchers("/api/admin/**").hasAnyRole(PLATAFORMA, AJUNTAMENT, ENTITAT)
                        .requestMatchers("/api/auth/jo", "/api/auth/contrasenya").authenticated()
                        .anyRequest().permitAll())
                .oauth2ResourceServer(o -> o
                        .jwt(jwt -> jwt.jwtAuthenticationConverter(rolDelToken()))
                        .authenticationEntryPoint(senseSessio()))
                .exceptionHandling(e -> e
                        .authenticationEntryPoint(senseSessio())
                        .accessDeniedHandler(sensePermis()));
        return http.build();
    }

    /** El rol del token («rol»: "ADMIN_ENTITAT") es convertix en l'autoritat ROLE_ADMIN_ENTITAT. */
    private static JwtAuthenticationConverter rolDelToken() {
        JwtGrantedAuthoritiesConverter rols = new JwtGrantedAuthoritiesConverter();
        rols.setAuthoritiesClaimName("rol");
        rols.setAuthorityPrefix("ROLE_");
        JwtAuthenticationConverter convertidor = new JwtAuthenticationConverter();
        convertidor.setJwtGrantedAuthoritiesConverter(rols);
        return convertidor;
    }

    private static AuthenticationEntryPoint senseSessio() {
        return (peticio, resposta, error) -> json(resposta, HttpServletResponse.SC_UNAUTHORIZED,
                "Cal iniciar sessió (o la sessió ha caducat)");
    }

    private static AccessDeniedHandler sensePermis() {
        return (peticio, resposta, error) -> json(resposta, HttpServletResponse.SC_FORBIDDEN,
                "El teu rol no permet fer això");
    }

    private static void json(HttpServletResponse resposta, int estat, String missatge) throws IOException {
        resposta.setStatus(estat);
        resposta.setContentType("application/json");
        resposta.setCharacterEncoding("UTF-8");
        resposta.getWriter().write("{\"error\":\"" + missatge + "\"}");
    }

    // ------------------------------------------------------------------ contrasenyes i tokens

    /** BCrypt: a la BD només es guarda el hash, mai la contrasenya. */
    @Bean
    public PasswordEncoder xifrador() {
        return new BCryptPasswordEncoder();
    }

    /**
     * Clau que firma els tokens. Amb la clau pública del repositori qualsevol podria fabricar un token
     * d'administrador: en eixe cas se'n genera una aleatòria, que dura fins que es reinicia l'API.
     */
    @Bean
    public SecretKey clauJwt(@Value("${ribera.jwt.secret}") String secret) {
        if (ValorsPublics.esClauJwt(secret)) {
            registre.warn("JWT_SECRET té el valor públic del repositori: s'usa una clau aleatòria. "
                    + "Les sessions es tancaran cada vegada que es reinicie l'API. Poseu una JWT_SECRET pròpia.");
            byte[] aleatoria = new byte[32];
            new SecureRandom().nextBytes(aleatoria);
            return new SecretKeySpec(aleatoria, "HmacSHA256");
        }
        byte[] bytes = secret.getBytes(StandardCharsets.UTF_8);
        if (bytes.length < 32) {
            throw new IllegalStateException("JWT_SECRET ha de tindre almenys 32 caràcters");
        }
        return new SecretKeySpec(bytes, "HmacSHA256");
    }

    @Bean
    public JwtEncoder codificadorJwt(SecretKey clau) {
        return new NimbusJwtEncoder(new ImmutableSecret<>(clau));
    }

    @Bean
    public JwtDecoder descodificadorJwt(SecretKey clau) {
        return NimbusJwtDecoder.withSecretKey(clau).macAlgorithm(MacAlgorithm.HS256).build();
    }
}
