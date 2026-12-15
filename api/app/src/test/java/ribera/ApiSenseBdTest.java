package ribera;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import tools.jackson.databind.ObjectMapper;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Una API que apunta a una base de dades que no existeix: ha de respondre 503 en JSON
 * sense ensenyar detalls interns. No necessita PostgreSQL, per això s'executa sempre.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.datasource.url=jdbc:postgresql://localhost:1/no",
        "spring.datasource.username=x",
        "spring.datasource.password=x",
        "spring.datasource.hikari.connection-timeout=1000"
})
class ApiSenseBdTest {

    private static final HttpClient http = HttpClient.newHttpClient();
    private static final ObjectMapper json = new ObjectMapper();

    @LocalServerPort
    private int port;

    @Test
    void error503EnJsonSenseDetallsInterns() throws Exception {
        for (String ruta : new String[]{"/api/centres", "/api/salut"}) {
            HttpResponse<String> r = get(ruta);
            assertEquals(503, r.statusCode(), ruta);
            String missatge = json.readTree(r.body()).get("error").asString();
            assertFalse(missatge.contains("jdbc"), missatge);   // no ensenyem l'adreça de la BD
        }
    }

    @Test
    void elsParametresEsComprovenAbansDAnarALaBd() throws Exception {
        assertEquals(400, get("/api/centres/abc").statusCode());
        assertEquals(400, get("/api/serveis/-3").statusCode());
        assertEquals(404, get("/api/res").statusCode());
    }

    private HttpResponse<String> get(String ruta) throws Exception {
        URI uri = URI.create("http://localhost:" + port + ruta);
        return http.send(HttpRequest.newBuilder(uri).build(), HttpResponse.BodyHandlers.ofString());
    }
}
