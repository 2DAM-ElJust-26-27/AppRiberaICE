package ribera.importador;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import ribera.model.Cataleg;
import ribera.model.Centre;
import ribera.model.Municipi;
import ribera.model.Referencia;

/**
 * Llig un fitxer CSV. No podem fer split(",") perquè hi ha textos amb comes
 * entre cometes, com "Cullera, València".
 * Regla de les dades: \N sense cometes vol dir nul.
 */
public class LectorCsv {

    // ------------------------------------------------------------------ fitxers del projecte → entitats

    /** catalegs.csv: forma_juridica, tipus_centre i collectiu en un sol fitxer (columna «tipus»). */
    public static List<Cataleg> catalegs(Path fitxer) throws IOException {
        List<Cataleg> resultat = new ArrayList<>();
        for (Map<String, String> fila : llegeix(fitxer)) {
            resultat.add(new Cataleg(fila.get("tipus"), fila.get("codi"), fila.get("nom")));
        }
        return resultat;
    }

    /** territori.csv: cada municipi repeteix el codi i el nom de la seua comarca. */
    public static List<Municipi> territori(Path fitxer) throws IOException {
        List<Municipi> resultat = new ArrayList<>();
        for (Map<String, String> fila : llegeix(fitxer)) {
            Referencia comarca = new Referencia(null, fila.get("comarca_codi"), fila.get("comarca_nom"));
            resultat.add(new Municipi(null, fila.get("codi"), fila.get("nom"), comarca));
        }
        return resultat;
    }

    /** punts-centres.csv (complements): només codi del centre, coordenades i precisió. */
    public static List<Centre> punts(Path fitxer) throws IOException {
        List<Centre> resultat = new ArrayList<>();
        for (Map<String, String> fila : llegeix(fitxer)) {
            resultat.add(new Centre(null, fila.get("codi"), null, null, null, null, null, null, null,
                    Double.valueOf(fila.get("latitud")), Double.valueOf(fila.get("longitud")),
                    fila.get("precisio_punt"), null, null, null, null));
        }
        return resultat;
    }

    // ------------------------------------------------------------------ CSV genèric

    public static List<Map<String, String>> llegeix(Path fitxer) throws IOException {
        return parseja(Files.readString(fitxer));
    }

    /** Torna una llista de files. Cada fila és un mapa capçalera → valor. */
    public static List<Map<String, String>> parseja(String text) {
        List<List<String>> files = new ArrayList<>();
        List<String> fila = new ArrayList<>();
        StringBuilder camp = new StringBuilder();
        boolean dinsCometes = false;
        boolean teniaCometes = false;

        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (dinsCometes) {
                if (ch == '"' && i + 1 < text.length() && text.charAt(i + 1) == '"') {
                    camp.append('"');   // "" dins de cometes és una cometa
                    i++;
                } else if (ch == '"') {
                    dinsCometes = false;
                } else {
                    camp.append(ch);    // dins de cometes, les comes i salts són text
                }
            } else if (ch == '"') {
                dinsCometes = true;
                teniaCometes = true;
            } else if (ch == ',' || ch == '\n') {
                fila.add(valor(camp, teniaCometes));
                camp.setLength(0);
                teniaCometes = false;
                if (ch == '\n') {
                    files.add(fila);
                    fila = new ArrayList<>();
                }
            } else if (ch != '\r') {
                camp.append(ch);
            }
        }
        if (camp.length() > 0 || !fila.isEmpty()) {   // última fila sense salt de línia
            fila.add(valor(camp, teniaCometes));
            files.add(fila);
        }

        // La primera fila és la capçalera
        List<String> capcalera = files.get(0);
        List<Map<String, String>> resultat = new ArrayList<>();
        for (int i = 1; i < files.size(); i++) {
            List<String> f = files.get(i);
            if (f.size() != capcalera.size()) {
                throw new IllegalArgumentException("La fila " + (i + 1) + " no té " + capcalera.size() + " columnes");
            }
            Map<String, String> mapa = new HashMap<>();
            for (int j = 0; j < capcalera.size(); j++) {
                mapa.put(capcalera.get(j), f.get(j));
            }
            resultat.add(mapa);
        }
        return resultat;
    }

    private static String valor(StringBuilder camp, boolean teniaCometes) {
        String text = camp.toString();
        if (!teniaCometes && text.equals("\\N")) return null;
        return text;
    }
}
