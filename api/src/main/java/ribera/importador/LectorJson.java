package ribera.importador;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import ribera.model.Centre;
import ribera.model.Contacte;
import ribera.model.Horari;
import ribera.model.Prestacio;
import ribera.model.Referencia;
import ribera.model.Servei;

import java.io.IOException;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

/** Llig centres.json i serveis.json i els convertix en objectes Centre i Servei. */
public class LectorJson {

    private static final ObjectMapper JSON = new ObjectMapper();

    private LectorJson() {
    }

    public static List<Centre> centres(Path fitxer) throws IOException {
        List<Centre> resultat = new ArrayList<>();
        for (JsonNode n : JSON.readTree(fitxer.toFile())) {
            resultat.add(new Centre(
                    null,
                    text(n, "codi"),
                    text(n, "nom"),
                    Referencia.perCodi(text(n, "tipus_centre_codi")),
                    Referencia.perCodi(text(n, "titular_codi")),
                    Referencia.perCodi(text(n, "gestor_codi")),
                    text(n, "adreca"),
                    Referencia.perCodi(text(n, "municipi_codi")),
                    text(n, "codi_postal"),
                    numero(n, "latitud"),
                    numero(n, "longitud"),
                    text(n, "precisio_punt"),
                    contactes(n), horaris(n), null));
        }
        return resultat;
    }

    public static List<Servei> serveis(Path fitxer) throws IOException {
        List<Servei> resultat = new ArrayList<>();
        for (JsonNode n : JSON.readTree(fitxer.toFile())) {
            List<Referencia> collectius = new ArrayList<>();
            for (JsonNode col : llista(n, "collectius")) {
                collectius.add(Referencia.perCodi(col.asText()));
            }
            // Los horarios de un servicio deben pertenecer a una prestación concreta.
            if (!horaris(n).isEmpty()) {
                throw new ErrorImportacio(fitxer.getFileName().toString(), text(n, "codi") + ".horaris",
                        "els horaris han d'estar dins de prestacions");
            }
            List<Prestacio> prestacions = new ArrayList<>();
            for (JsonNode p : llista(n, "prestacions")) {
                List<Referencia> centres = new ArrayList<>();
                for (JsonNode pc : llista(p, "centres")) {
                    centres.add(Referencia.perCodi(text(pc, "centre_codi")));
                }
                // Leemos los horarios de la prestación junto con sus referencias.
                prestacions.add(new Prestacio(Referencia.perCodi(text(p, "entitat_codi")), centres, horaris(p)));
            }
            resultat.add(new Servei(
                    null,
                    text(n, "codi"),
                    text(n, "nom"),
                    text(n, "descripcio"),
                    text(n, "modalitat_codi"),
                    text(n, "via_acces"),
                    text(n, "cobertura"),
                    text(n, "observacions"),
                    collectius, null, null,
                    contactes(n), null, prestacions));
        }
        return resultat;
    }

    private static List<Contacte> contactes(JsonNode n) {
        List<Contacte> resultat = new ArrayList<>();
        for (JsonNode c : llista(n, "contactes")) {
            resultat.add(new Contacte(text(c, "tipus"), text(c, "valor")));
        }
        return resultat;
    }

    private static List<Horari> horaris(JsonNode n) {
        List<Horari> resultat = new ArrayList<>();
        for (JsonNode h : llista(n, "horaris")) {
            resultat.add(new Horari(text(h, "tipus"), text(h, "descripcio")));
        }
        return resultat;
    }

    /** Una llista del JSON. Si el camp no hi és o és null, una llista buida. */
    private static Iterable<JsonNode> llista(JsonNode n, String camp) {
        JsonNode v = n.get(camp);
        return (v == null || v.isNull()) ? List.of() : v;
    }

    private static String text(JsonNode n, String camp) {
        JsonNode v = n.get(camp);
        return (v == null || v.isNull()) ? null : v.asText().trim();
    }

    private static Double numero(JsonNode n, String camp) {
        JsonNode v = n.get(camp);
        return (v == null || v.isNull()) ? null : v.asDouble();
    }
}
