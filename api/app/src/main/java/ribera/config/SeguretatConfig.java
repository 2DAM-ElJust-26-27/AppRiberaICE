package ribera.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;

/**
 * Qui pot entrar a on:
 *   - Qualsevol GET de /api és públic (l'app d'usuari no necessita iniciar sessió).
 *   - GET /api/sessio, i qualsevol POST, PUT o DELETE, exigixen usuari i contrasenya (HTTP Basic).
 * Sense sessions ni cookies: l'app envia usuari i contrasenya en cada petició, per això
 * no cal protecció CSRF.
 */
@Configuration
public class SeguretatConfig {

    @Bean
    public PasswordEncoder xifrador() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain filtres(HttpSecurity http) throws Exception {
        http
                .cors(Customizer.withDefaults())
                .csrf(csrf -> csrf.disable())
                .sessionManagement(sessio -> sessio.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .httpBasic(basic -> basic.authenticationEntryPoint(senseSessio()))
                .exceptionHandling(errors -> errors.authenticationEntryPoint(senseSessio()))
                .authorizeHttpRequests(regles -> regles
                        .requestMatchers("/error").permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/sessio").authenticated()
                        .requestMatchers(HttpMethod.GET, "/api/**", "/v3/api-docs/**",
                                "/swagger-ui/**", "/swagger-ui.html").permitAll()
                        .anyRequest().authenticated());
        return http.build();
    }

    /**
     * 401 en JSON, com la resta d'errors de l'API. Sense la capçalera WWW-Authenticate,
     * perquè el navegador no òbriga el seu propi quadre d'usuari i contrasenya.
     */
    private AuthenticationEntryPoint senseSessio() {
        return (peticio, resposta, excepcio) -> {
            resposta.setStatus(401);
            resposta.setContentType("application/json;charset=UTF-8");
            resposta.getWriter().write("{\"error\":\"Cal iniciar sessió amb un usuari i una contrasenya correctes\"}");
        };
    }
}