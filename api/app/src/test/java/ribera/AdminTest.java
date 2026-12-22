package ribera;

import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Administració: login, rutes protegides per rol i àmbit de cada admin.
 * Usuaris de prova (config/application.properties de test): admin@, ajuntament@ (Sueca),
 * entitat@ (la titular de més centres) i persona@ (buscador d'ocupació).
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@EnabledIfEnvironmentVariable(named = "BD_PROVES_URL", matches = ".+")
class AdminTest {

    private static final String DEMO = "ribera-proves-1234";
    private static final HttpClient http = HttpClient.newHttpClient();
    private static final ObjectMapper json = new ObjectMapper();
    private static BaseDadesProves bd;

    @LocalServerPort
    private int port;

    @BeforeAll
    static void preparaDades() throws Exception {
        bd = ProvesBd.ambDades();
    }

    @DynamicPropertySource
    static void baseDadesDeProves(DynamicPropertyRegistry propietats) {
        propietats.add("spring.datasource.url", () -> System.getenv("BD_PROVES_URL"));
        propietats.add("spring.datasource.username", () -> "ribera");
        propietats.add("spring.datasource.password", () -> "ribera");
    }

    // ---------------------------------------------------------------- login i rutes protegides

    @Test
    void loginCorrecteIIncorrecte() throws Exception {
        HttpResponse<String> mal = peticio("POST", "/api/auth/login", null,
                Map.of("correu", "admin@ribera.local", "contrasenya", "dolenta"));
        assertEquals(401, mal.statusCode());
        assertEquals("Correu o contrasenya incorrectes", cos(mal).get("error").asString());

        JsonNode sessio = cos(peticio("POST", "/api/auth/login", null,
                Map.of("correu", "ADMIN@ribera.local", "contrasenya", "admin-proves-1234")));
        assertFalse(sessio.get("token").asString().isBlank());
        assertEquals("ADMIN_PLATAFORMA", sessio.get("usuari").get("rol").asString());
        assertFalse(sessio.get("usuari").has("contrasenya"));
    }

    @Test
    void despresDeCincFalladesElLoginEsBloqueja() throws Exception {
        Map<String, String> dolentes = Map.of("correu", "ningu@ribera.local", "contrasenya", "dolenta");
        for (int i = 0; i < 5; i++) {
            assertEquals(401, peticio("POST", "/api/auth/login", null, dolentes).statusCode());
        }
        HttpResponse<String> r = peticio("POST", "/api/auth/login", null, dolentes);
        assertEquals(429, r.statusCode());
        assertTrue(cos(r).get("error").asString().startsWith("Massa intents"));
        assertTrue(r.headers().firstValueAsLong("Retry-After").orElse(0) > 0);
        // els altres comptes continuen entrant
        token("persona@ribera.local", DEMO);
    }

    @Test
    void senseTokenOAmbTokenFalsEs401() throws Exception {
        assertEquals(401, peticio("GET", "/api/admin/centres", null, null).statusCode());
        assertEquals(401, peticio("GET", "/api/admin/centres", "no.es.un.token", null).statusCode());
        assertTrue(cos(peticio("GET", "/api/auth/jo", null, null)).has("error"));
    }

    @Test
    void elsRolsNoEntrenOnNoToca() throws Exception {
        String persona = token("persona@ribera.local", DEMO);
        String ajuntament = token("ajuntament@ribera.local", DEMO);
        String entitat = token("entitat@ribera.local", DEMO);

        assertEquals(403, peticio("GET", "/api/admin/centres", persona, null).statusCode());
        assertEquals(403, peticio("GET", "/api/admin/usuaris", ajuntament, null).statusCode());
        assertEquals(403, peticio("GET", "/api/admin/entitats", ajuntament, null).statusCode());
        assertEquals(403, peticio("GET", "/api/admin/usuaris", entitat, null).statusCode());
        assertEquals(403, peticio("POST", "/api/admin/serveis", entitat, Map.of("nom", "X")).statusCode());
        // la consulta pública continua oberta per a tothom
        assertEquals(200, peticio("GET", "/api/centres", null, null).statusCode());
    }

    // ---------------------------------------------------------------- àmbit de cada admin

    @Test
    void ajuntamentNomesElSeuMunicipi() throws Exception {
        String ajuntament = token("ajuntament@ribera.local", DEMO);
        long sueca = ProvesBd.idMunicipi(bd, "Sueca");
        long cullera = ProvesBd.idMunicipi(bd, "Cullera");

        JsonNode centres = cos(peticio("GET", "/api/admin/centres", ajuntament, null));
        assertTrue(centres.size() > 0);
        for (JsonNode c : centres) assertEquals(sueca, c.get("municipi").get("id").asLong());

        // un centre nou sense municipi va al seu; amb un altre municipi, prohibit
        JsonNode nou = cos(peticio("POST", "/api/admin/centres", ajuntament, Map.of("nom", "Centre de prova Sueca")));
        assertEquals(sueca, nou.get("municipi").get("id").asLong());
        assertEquals(403, peticio("POST", "/api/admin/centres", ajuntament,
                Map.of("nom", "Fora", "municipiId", cullera)).statusCode());

        // no pot tocar un centre d'un altre municipi
        long centreCullera = bd.una("SELECT id FROM centre WHERE municipi_id = ? LIMIT 1", rs -> rs.getLong(1), cullera);
        assertEquals(403, peticio("PUT", "/api/admin/centres/" + centreCullera, ajuntament,
                Map.of("nom", "Canviat")).statusCode());
        assertEquals(403, peticio("DELETE", "/api/admin/centres/" + centreCullera, ajuntament, null).statusCode());

        long id = nou.get("id").asLong();
        assertEquals(204, peticio("DELETE", "/api/admin/centres/" + id, ajuntament, null).statusCode());
        assertEquals(404, peticio("GET", "/api/centres/" + id, null, null).statusCode());
    }

    @Test
    void entitatNomesLaSeua() throws Exception {
        String entitat = token("entitat@ribera.local", DEMO);
        long propia = cos(peticio("GET", "/api/auth/jo", entitat, null)).get("entitat").get("id").asLong();

        JsonNode entitats = cos(peticio("GET", "/api/admin/entitats", entitat, null));
        assertEquals(1, entitats.size());
        assertEquals(propia, entitats.get(0).get("id").asLong());

        long altra = bd.una("SELECT id FROM entitat WHERE id <> ? LIMIT 1", rs -> rs.getLong(1), propia);
        assertEquals(403, peticio("PUT", "/api/admin/entitats/" + altra, entitat, Map.of("nom", "X")).statusCode());
        assertEquals(403, peticio("GET", "/api/admin/entitats/" + altra + "/prestacions", entitat, null).statusCode());

        // els seus centres: és titular o gestora de tots
        for (JsonNode c : cos(peticio("GET", "/api/admin/centres", entitat, null))) {
            boolean titular = c.has("titular") && c.get("titular").get("id").asLong() == propia;
            boolean gestor = c.has("gestor") && c.get("gestor").get("id").asLong() == propia;
            assertTrue(titular || gestor);
        }

        // un centre nou queda amb l'entitat de titular
        JsonNode centre = cos(peticio("POST", "/api/admin/centres", entitat, Map.of("nom", "Centre nou de l'entitat")));
        assertEquals(propia, centre.get("titular").get("id").asLong());

        // prestacions: afig un servei al centre nou, el llista i l'esborra
        long servei = bd.una("SELECT id FROM servei ORDER BY id LIMIT 1", rs -> rs.getLong(1));
        HttpResponse<String> creada = peticio("POST", "/api/admin/entitats/" + propia + "/prestacions", entitat,
                Map.of("serveiId", servei, "centreIds", java.util.List.of(centre.get("id").asLong())));
        assertEquals(201, creada.statusCode());
        JsonNode prestacio = cos(creada);
        assertEquals(1, prestacio.get("centres").size());
        JsonNode sense = cos(peticio("PUT", "/api/admin/prestacions/" + prestacio.get("id").asLong(), entitat,
                Map.of("centreIds", java.util.List.of())));
        assertEquals(0, sense.get("centres").size());
        assertEquals(204, peticio("DELETE", "/api/admin/prestacions/" + prestacio.get("id").asLong(), entitat, null)
                .statusCode());
        assertEquals(204, peticio("DELETE", "/api/admin/centres/" + centre.get("id").asLong(), entitat, null).statusCode());
    }

    @Test
    void esborrarUnCentreEsborraElQueEnDepen() throws Exception {
        String entitat = token("entitat@ribera.local", DEMO);
        long propia = cos(peticio("GET", "/api/auth/jo", entitat, null)).get("entitat").get("id").asLong();
        long centre = cos(peticio("POST", "/api/admin/centres", entitat,
                Map.of("nom", "Centre que s'esborrarà", "municipiId", ProvesBd.idMunicipi(bd, "Sueca")))).get("id").asLong();
        bd.una("INSERT INTO contacte (centre_id, tipus, valor) VALUES (?, 'correu', 'x@x.x') RETURNING id", rs -> rs.getLong(1), centre);

        // un servei que l'entitat encara no presta, només en aquest centre
        long servei = bd.una("""
                SELECT s.id FROM servei s WHERE NOT EXISTS
                  (SELECT 1 FROM prestacio p WHERE p.servei_id = s.id AND p.entitat_id = ?) ORDER BY s.id LIMIT 1""",
                rs -> rs.getLong(1), propia);
        long prestacio = cos(peticio("POST", "/api/admin/entitats/" + propia + "/prestacions", entitat,
                Map.of("serveiId", servei, "centreIds", java.util.List.of(centre)))).get("id").asLong();
        long vacant = cos(peticio("POST", "/api/admin/vacants", entitat, Map.of("titol", "Al centre",
                "categoriaId", ProvesBd.idCataleg(bd, "categoria_ocupacio", "NETEJA"), "centreId", centre))).get("id").asLong();

        assertEquals(204, peticio("DELETE", "/api/admin/centres/" + centre, entitat, null).statusCode());
        assertEquals(0L, (long) bd.una("SELECT count(*) FROM contacte WHERE centre_id = ?", rs -> rs.getLong(1), centre));
        assertEquals(0L, (long) bd.una("SELECT count(*) FROM vacant WHERE id = ?", rs -> rs.getLong(1), vacant));
        assertEquals(0L, (long) bd.una("SELECT count(*) FROM prestacio WHERE id = ?", rs -> rs.getLong(1), prestacio));
    }

    // ---------------------------------------------------------------- plataforma

    @Test
    void plataformaGestionaEntitatsServeisIUsuaris() throws Exception {
        String admin = token("admin@ribera.local", "admin-proves-1234");

        JsonNode entitat = cos(peticio("POST", "/api/admin/entitats", admin, Map.of("nom", "  Entitat nova  ")));
        assertEquals("Entitat nova", entitat.get("nom").asString());
        long entitatId = entitat.get("id").asLong();

        long collectiu = ProvesBd.idCataleg(bd, "collectiu", "COL_SMG");
        JsonNode servei = cos(peticio("POST", "/api/admin/serveis", admin,
                Map.of("nom", "Servei nou", "collectiuIds", java.util.List.of(collectiu))));
        assertEquals(1, servei.get("collectius").size());
        assertEquals(204, peticio("DELETE", "/api/admin/serveis/" + servei.get("id").asLong(), admin, null).statusCode());

        // usuari d'entitat per a l'entitat nova: l'entitat ja no es pot esborrar
        Map<String, Object> dades = Map.of("nom", "Nova", "correu", "nova@ribera.local",
                "contrasenya", "contrasenya-nova", "rol", "ADMIN_ENTITAT", "entitatId", entitatId);
        JsonNode usuari = cos(peticio("POST", "/api/admin/usuaris", admin, dades));
        assertEquals("ADMIN_ENTITAT", usuari.get("rol").asString());
        assertEquals(409, peticio("POST", "/api/admin/usuaris", admin, dades).statusCode());
        assertEquals(409, peticio("DELETE", "/api/admin/entitats/" + entitatId, admin, null).statusCode());

        // falta el municipi d'un admin d'ajuntament
        assertEquals(400, peticio("POST", "/api/admin/usuaris", admin, Map.of("nom", "A", "correu", "a@ribera.local",
                "contrasenya", "contrasenya-a", "rol", "ADMIN_AJUNTAMENT")).statusCode());

        // desactivat: ja no entra ni amb el token que tenia
        String tokenNova = token("nova@ribera.local", "contrasenya-nova");
        long usuariId = usuari.get("id").asLong();
        assertEquals(200, peticio("PUT", "/api/admin/usuaris/" + usuariId, admin, Map.of("nom", "Nova",
                "correu", "nova@ribera.local", "rol", "ADMIN_ENTITAT", "entitatId", entitatId, "actiu", false))
                .statusCode());
        assertEquals(403, peticio("GET", "/api/admin/entitats", tokenNova, null).statusCode());
        assertEquals(401, peticio("POST", "/api/auth/login", null,
                Map.of("correu", "nova@ribera.local", "contrasenya", "contrasenya-nova")).statusCode());

        assertEquals(204, peticio("DELETE", "/api/admin/usuaris/" + usuariId, admin, null).statusCode());
        assertEquals(204, peticio("DELETE", "/api/admin/entitats/" + entitatId, admin, null).statusCode());
    }

    @Test
    void registreDeBuscadorOcupacio() throws Exception {
        HttpResponse<String> r = peticio("POST", "/api/auth/registre", null,
                Map.of("nom", "Marta", "correu", "marta@ribera.local", "contrasenya", "curta"));
        assertEquals(400, r.statusCode());

        r = peticio("POST", "/api/auth/registre", null,
                Map.of("nom", "Marta", "correu", "marta@ribera.local", "contrasenya", "contrasenya-marta"));
        assertEquals(201, r.statusCode());
        String token = cos(r).get("token").asString();
        assertEquals("BUSCADOR_OCUPACIO", cos(peticio("GET", "/api/auth/jo", token, null)).get("rol").asString());
        assertEquals(403, peticio("GET", "/api/admin/centres", token, null).statusCode());

        assertEquals(204, peticio("PUT", "/api/auth/contrasenya", token,
                Map.of("actual", "contrasenya-marta", "nova", "contrasenya-nova-marta")).statusCode());
        assertEquals(200, peticio("POST", "/api/auth/login", null,
                Map.of("correu", "marta@ribera.local", "contrasenya", "contrasenya-nova-marta")).statusCode());
    }

    // ---------------------------------------------------------------- activar i desactivar

    @Test
    void unCentreDesactivatNoIxALaConsultaPublica() throws Exception {
        String ajuntament = token("ajuntament@ribera.local", DEMO);
        long id = cos(peticio("POST", "/api/admin/centres", ajuntament, Map.of("nom", "Centre per desactivar"))).get("id").asLong();
        assertEquals(200, peticio("GET", "/api/centres/" + id, null, null).statusCode());

        JsonNode desactivat = cos(peticio("PUT", "/api/admin/centres/" + id + "/actiu", ajuntament, Map.of("actiu", false)));
        assertFalse(desactivat.get("actiu").asBoolean());
        assertEquals(404, peticio("GET", "/api/centres/" + id, null, null).statusCode());
        for (JsonNode c : cos(peticio("GET", "/api/centres", null, null))) {
            assertNotEquals(id, c.get("id").asLong());
            assertFalse(c.has("actiu"));   // la consulta pública no canvia de format
        }
        // a l'administració continua eixint, marcat com a desactivat
        boolean trobat = false;
        for (JsonNode c : cos(peticio("GET", "/api/admin/centres", ajuntament, null))) {
            if (c.get("id").asLong() == id) {
                trobat = true;
                assertFalse(c.get("actiu").asBoolean());
            }
        }
        assertTrue(trobat);

        assertEquals(200, peticio("PUT", "/api/admin/centres/" + id + "/actiu", ajuntament, Map.of("actiu", true)).statusCode());
        assertEquals(200, peticio("GET", "/api/centres/" + id, null, null).statusCode());
        assertEquals(204, peticio("DELETE", "/api/admin/centres/" + id, ajuntament, null).statusCode());
    }

    @Test
    void serveisIEntitatsDesactivats() throws Exception {
        String admin = token("admin@ribera.local", "admin-proves-1234");
        long servei = bd.una("SELECT id FROM servei ORDER BY id LIMIT 1", rs -> rs.getLong(1));
        int abans = cos(peticio("GET", "/api/serveis", null, null)).size();
        assertEquals(200, peticio("PUT", "/api/admin/serveis/" + servei + "/actiu", admin, Map.of("actiu", false)).statusCode());
        assertEquals(abans - 1, cos(peticio("GET", "/api/serveis", null, null)).size());
        assertEquals(404, peticio("GET", "/api/serveis/" + servei, null, null).statusCode());
        assertFalse(cos(peticio("GET", "/api/admin/serveis/" + servei, admin, null)).get("actiu").asBoolean());
        assertEquals(200, peticio("PUT", "/api/admin/serveis/" + servei + "/actiu", admin, Map.of("actiu", true)).statusCode());
        assertEquals(abans, cos(peticio("GET", "/api/serveis", null, null)).size());

        // l'admin d'entitat pot desactivar la seua entitat, però no una altra
        String entitat = token("entitat@ribera.local", DEMO);
        long propia = cos(peticio("GET", "/api/auth/jo", entitat, null)).get("entitat").get("id").asLong();
        long altra = bd.una("SELECT id FROM entitat WHERE id <> ? LIMIT 1", rs -> rs.getLong(1), propia);
        assertEquals(403, peticio("PUT", "/api/admin/entitats/" + altra + "/actiu", entitat, Map.of("actiu", false)).statusCode());
        assertEquals(200, peticio("PUT", "/api/admin/entitats/" + propia + "/actiu", entitat, Map.of("actiu", false)).statusCode());
        assertEquals(404, peticio("GET", "/api/entitats/" + propia, null, null).statusCode());
        assertEquals(200, peticio("PUT", "/api/admin/entitats/" + propia + "/actiu", entitat, Map.of("actiu", true)).statusCode());
        assertEquals(400, peticio("PUT", "/api/admin/entitats/" + propia + "/actiu", entitat, Map.of()).statusCode());
    }

    // ---------------------------------------------------------------- vacants

    @Test
    void vacantsPublicadesPerAjuntamentIEntitat() throws Exception {
        String ajuntament = token("ajuntament@ribera.local", DEMO);
        String entitat = token("entitat@ribera.local", DEMO);
        String persona = token("persona@ribera.local", DEMO);
        long sueca = ProvesBd.idMunicipi(bd, "Sueca");
        long cullera = ProvesBd.idMunicipi(bd, "Cullera");
        long neteja = ProvesBd.idCataleg(bd, "categoria_ocupacio", "NETEJA");
        long cures = ProvesBd.idCataleg(bd, "categoria_ocupacio", "CURES");

        // l'ajuntament publica sempre al seu municipi
        JsonNode v1 = cos(peticio("POST", "/api/admin/vacants", ajuntament,
                Map.of("titol", "Neteja municipal", "categoriaId", neteja, "dataLimit", "2099-12-31")));
        assertEquals(sueca, v1.get("municipi").get("id").asLong());
        assertFalse(v1.has("entitat"));
        assertEquals(403, peticio("POST", "/api/admin/vacants", ajuntament,
                Map.of("titol", "Fora", "categoriaId", neteja, "municipiId", cullera)).statusCode());

        // l'entitat publica a nom seu; necessita municipi o un dels seus centres
        assertEquals(400, peticio("POST", "/api/admin/vacants", entitat, Map.of("titol", "X", "categoriaId", cures)).statusCode());
        JsonNode v2 = cos(peticio("POST", "/api/admin/vacants", entitat,
                Map.of("titol", "Gerocultora", "categoriaId", cures, "municipiId", cullera, "places", 2)));
        assertTrue(v2.has("entitat"));
        // no pot tocar la de l'ajuntament
        assertEquals(403, peticio("PUT", "/api/admin/vacants/" + v1.get("id").asLong() + "/actiu", entitat,
                Map.of("actiu", false)).statusCode());

        // només els buscadors d'ocupació les veuen a Kevin
        assertEquals(401, peticio("GET", "/api/vacants", null, null).statusCode());
        assertEquals(403, peticio("GET", "/api/vacants", ajuntament, null).statusCode());
        assertEquals(2, cos(peticio("GET", "/api/vacants", persona, null)).size());
        JsonNode aSueca = cos(peticio("GET", "/api/vacants?municipi=" + sueca, persona, null));
        assertEquals(1, aSueca.size());
        assertEquals("Neteja municipal", aSueca.get(0).get("titol").asString());
        assertEquals("2099-12-31", aSueca.get(0).get("dataLimit").asString());
        assertEquals(1, cos(peticio("GET", "/api/vacants?municipi=" + cullera + "&categoria=" + cures, persona, null)).size());
        assertEquals(0, cos(peticio("GET", "/api/vacants?municipi=" + cullera + "&categoria=" + neteja, persona, null)).size());

        // desactivada o caducada: ja no ix
        long id1 = v1.get("id").asLong();
        assertEquals(200, peticio("PUT", "/api/admin/vacants/" + id1 + "/actiu", ajuntament, Map.of("actiu", false)).statusCode());
        assertEquals(404, peticio("GET", "/api/vacants/" + id1, persona, null).statusCode());
        assertEquals(400, peticio("PUT", "/api/admin/vacants/" + id1, ajuntament,
                Map.of("titol", "X", "categoriaId", neteja, "dataLimit", "31/12/2099")).statusCode());
        assertEquals(204, peticio("DELETE", "/api/admin/vacants/" + id1, ajuntament, null).statusCode());
        assertEquals(204, peticio("DELETE", "/api/admin/vacants/" + v2.get("id").asLong(), entitat, null).statusCode());
    }

    // ---------------------------------------------------------------- ajudes

    private String token(String correu, String contrasenya) throws Exception {
        HttpResponse<String> r = peticio("POST", "/api/auth/login", null,
                Map.of("correu", correu, "contrasenya", contrasenya));
        assertEquals(200, r.statusCode(), r.body());
        return cos(r).get("token").asString();
    }

    private HttpResponse<String> peticio(String metode, String ruta, String token, Object cos) throws Exception {
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create("http://localhost:" + port + ruta));
        if (token != null) b.header("Authorization", "Bearer " + token);
        HttpRequest.BodyPublisher dades = cos == null ? HttpRequest.BodyPublishers.noBody()
                : HttpRequest.BodyPublishers.ofString(json.writeValueAsString(cos));
        if (cos != null) b.header("Content-Type", "application/json");
        b.method(metode, dades);
        return http.send(b.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static JsonNode cos(HttpResponse<String> r) {
        return json.readTree(r.body());
    }
}
