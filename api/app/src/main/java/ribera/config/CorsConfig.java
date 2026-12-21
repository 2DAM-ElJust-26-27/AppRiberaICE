package ribera.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * CORS: l'app Flutter web s'obri en un altre port, i el navegador només li deixa llegir
 * l'API si l'API ho permet. Els orígens vénen de la variable CORS_ORIGENS
 * (separats per comes). Per defecte, «*»: qualsevol origen.
 * L'administració també fa POST, PUT i DELETE i envia la capçalera Authorization.
 */
@Configuration
public class CorsConfig implements WebMvcConfigurer {

    private final String[] origens;

    public CorsConfig(@Value("${ribera.cors.origens}") String[] origens) {
        this.origens = origens;
    }

    @Override
    public void addCorsMappings(CorsRegistry registre) {
        registre.addMapping("/api/**")
                .allowedOriginPatterns(origens)
                .allowedMethods("GET", "HEAD", "POST", "PUT", "DELETE")
                .allowedHeaders("Authorization", "Content-Type");
    }
}
