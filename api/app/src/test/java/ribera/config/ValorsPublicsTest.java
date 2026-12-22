package ribera.config;

import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.junit.jupiter.api.Assertions.*;

/** Els valors que es poden llegir al repositori no servixen per a firmar tokens ni per a crear usuaris de prova. */
class ValorsPublicsTest {

    private final SeguretatConfig config = new SeguretatConfig();

    @Test
    void laClauPublicaDelRepositoriNoFirmaTokens() throws Exception {
        String publica = perDefecte("JWT_SECRET");
        String una = text(config.clauJwt(publica).getEncoded());
        String altra = text(config.clauJwt(publica).getEncoded());
        assertEquals(32, una.length());
        assertNotEquals(publica, una);
        assertNotEquals(una, altra);   // aleatòria cada vegada
    }

    @Test
    void unaClauPropiaEsRespecta() {
        String propia = "una-clau-propia-que-te-mes-de-32-caracters";
        assertEquals(propia, text(config.clauJwt(propia).getEncoded()));
        assertThrows(IllegalStateException.class, () -> config.clauJwt("curta"));
    }

    @Test
    void lesContrasenyesDelRepositoriEsReconeixen() throws Exception {
        assertTrue(ValorsPublics.esContrasenya(perDefecte("ADMIN_CONTRASENYA")));
        assertTrue(ValorsPublics.esContrasenya(perDefecte("USUARIS_DEMO_CONTRASENYA")));
        assertFalse(ValorsPublics.esContrasenya("una-de-propia"));
    }

    private static String text(byte[] bytes) {
        return new String(bytes, StandardCharsets.ISO_8859_1);
    }

    /** El valor per defecte de docker-compose.yml. Si algú el canvia allí, estes proves avisen. */
    private static String perDefecte(String nom) throws Exception {
        String compose = Files.readString(Path.of("../docker-compose.yml"));
        Matcher m = Pattern.compile(Pattern.quote("${" + nom + ":-") + "([^}]*)").matcher(compose);
        assertTrue(m.find(), nom);
        return m.group(1);
    }
}
