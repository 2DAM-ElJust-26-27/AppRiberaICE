package ribera;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.javalin.Javalin;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import ribera.repositori.BaseDades;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Peticions HTTP reals a l'API, amb els resultats esperats de comprovacions.json.
 * Requereix BD_PROVES_URL (vegeu ProvesBd).
 */
class ApiTest {

    private static Javalin app;
    private static BaseDades bd;
    private static final HttpClient http = HttpClient.newHttpClient();
    private static final ObjectMapper json = new ObjectMapper();

    @BeforeAll
    static void arranca() throws Exception {
        bd = ProvesBd.ambDades();
        app = Aplicacio.crea(bd).start(0);   // port 0 = qualsevol port lliure
    }

    @AfterAll
    static void para() {
        if (app != null) app.stop();
    }

    // ---------- llistes

    @Test
    void llistesSenceres() throws Exception {
        assertEquals(21, json("/api/centres").size());
        assertEquals(29, json("/api/serveis").size());
        assertEquals(19, json("/api/entitats").size());
    }

    @Test
    void serveisPrestatsACullera() throws Exception {
        long cullera = ProvesBd.idMunicipi(bd, "Cullera");
        assertEquals(List.of("SER12", "SER21", "SER23"), codis(json("/api/serveis?municipi=" + cullera)));
    }

    @Test
    void salutMentalGreuACulleraEsUnaLlistaBuida() throws Exception {
        long smg = ProvesBd.idCataleg(bd, "collectiu", "COL_SMG");
        long cullera = ProvesBd.idMunicipi(bd, "Cullera");
        HttpResponse<String> r = get("/api/serveis?collectiu=" + smg + "&municipi=" + cullera);
        assertEquals(200, r.statusCode());          // no és un error: simplement no n'hi ha
        assertEquals(0, json.readTree(r.body()).size());
    }

    @Test
    void salutMentalGreuASueca() throws Exception {
        long smg = ProvesBd.idCataleg(bd, "collectiu", "COL_SMG");
        long sueca = ProvesBd.idMunicipi(bd, "Sueca");
        assertEquals(List.of("SER16", "SER17"), codis(json("/api/serveis?collectiu=" + smg + "&municipi=" + sueca)));
    }

    @Test
    void centresResidencialsDeSueca() throws Exception {
        long residencial = ProvesBd.idCataleg(bd, "tipus_centre", "TC04");
        long sueca = ProvesBd.idMunicipi(bd, "Sueca");
        assertEquals(List.of("CEN01", "CEN04", "CEN08", "CEN09", "CEN13"),
                codis(json("/api/centres?municipi=" + sueca + "&tipus=" + residencial)));
    }

    @Test
    void centresAmbServeisPerAPersonesMajors() throws Exception {
        long majors = ProvesBd.idCataleg(bd, "collectiu", "COL_MAJORS");
        assertEquals(List.of("CEN05"), codis(json("/api/centres?collectiu=" + majors)));
    }

    @Test
    void laLlistaDeServeisPortaLesOpcionsDeLAssistent() throws Exception {
        JsonNode servei = json("/api/serveis/" + ProvesBd.idDe(bd, "servei", "SER12"));
        assertTrue(servei.has("prestacions"));
        JsonNode llista = json("/api/serveis?municipi=" + ProvesBd.idMunicipi(bd, "Cullera"));
        assertTrue(llista.get(0).has("collectius"));
        assertTrue(llista.get(0).has("municipis"));
        assertTrue(llista.get(0).has("tipusCentre"));
    }

    // ---------- fitxes

    @Test
    void fitxaDeCentreAmbServeisIPunt() throws Exception {
        JsonNode centre = json("/api/centres/" + ProvesBd.idDe(bd, "centre", "CEN05"));
        assertEquals("CEN05", centre.get("codi").asText());
        assertTrue(centre.get("serveis").size() > 0);
        assertTrue(centre.get("latitud").isNumber());
        assertTrue(centre.get("municipi").has("nom"));
    }

    @Test
    void fichaServicioConHorariosDePrestaciones() throws Exception {
        for (String codi : List.of("SER04", "SER05", "SER13", "SER14", "SER30")) {
            JsonNode servei = json("/api/serveis/" + ProvesBd.idDe(bd, "servei", codi));
            assertEquals(1, servei.get("horaris").size(), codi);
            assertTrue(servei.get("prestacions").size() > 0, codi);
            assertFalse(servei.get("prestacions").get(0).has("horaris"), codi);
        }
        JsonNode sasem = json("/api/serveis/" + ProvesBd.idDe(bd, "servei", "SER04"));
        assertEquals("DIARI", sasem.get("horaris").get(0).get("descripcio").asText());
    }

    // ---------- contracte d'errors

    @Test
    void error404SiNoExisteix() throws Exception {
        HttpResponse<String> r = get("/api/centres/999999");
        assertEquals(404, r.statusCode());
        assertTrue(json.readTree(r.body()).has("error"));
    }

    @Test
    void error404EnJsonSiLaRutaNoExisteix() throws Exception {
        HttpResponse<String> r = get("/api/res");
        assertEquals(404, r.statusCode());
        assertTrue(json.readTree(r.body()).has("error"));
    }

    @Test
    void error400SiElParametreNoEsValid() throws Exception {
        assertEquals(400, get("/api/centres/abc").statusCode());
        assertEquals(400, get("/api/serveis/-3").statusCode());
        assertEquals(400, get("/api/serveis?municipi=Cullera").statusCode());
    }

    @Test
    void error500EnJsonSenseDetallsInterns() throws Exception {
        // Una API que apunta a una base de dades que no existeix
        Javalin trencada = Aplicacio.crea(new BaseDades("jdbc:postgresql://localhost:1/no", "x", "x")).start(0);
        try {
            HttpResponse<String> r = http.send(HttpRequest.newBuilder(
                    URI.create("http://localhost:" + trencada.port() + "/api/centres")).build(),
                    HttpResponse.BodyHandlers.ofString());
            assertEquals(500, r.statusCode());
            String missatge = json.readTree(r.body()).get("error").asText();
            assertFalse(missatge.contains("jdbc"), missatge);   // no ensenyem l'adreça de la BD
        } finally {
            trencada.stop();
        }
    }

    // ---------- ajudes

    private static HttpResponse<String> get(String ruta) throws Exception {
        URI uri = URI.create("http://localhost:" + app.port() + ruta);
        return http.send(HttpRequest.newBuilder(uri).build(), HttpResponse.BodyHandlers.ofString());
    }

    private static JsonNode json(String ruta) throws Exception {
        HttpResponse<String> r = get(ruta);
        assertEquals(200, r.statusCode(), r.body());
        return json.readTree(r.body());
    }

    /** Codis d'origen d'una llista, ordenats (comprovacions.json no depén de l'ordre). */
    private static List<String> codis(JsonNode llista) {
        List<String> codis = new ArrayList<>();
        for (JsonNode n : llista) codis.add(n.get("codi").asText());
        codis.sort(null);
        return codis;
    }
}
