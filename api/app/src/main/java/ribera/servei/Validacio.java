package ribera.servei;

import ribera.model.Filtre;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.CentreDades;
import ribera.model.peticio.EntitatDades;
import ribera.model.peticio.ServeiDades;
import ribera.model.peticio.VacantDades;

import java.util.List;
import java.util.regex.Pattern;

/** Comprovacions comunes dels paràmetres i dels formularis. Els ID de PostgreSQL són sempre positius. */
final class Validacio {

    private static final Pattern CORREU = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    static final int CONTRASENYA_MINIMA = 8;

    private Validacio() {
    }

    static void id(long id) {
        if (id <= 0) {
            throw new ParametreInvalidException("L'id ha de ser un número positiu");
        }
    }

    static void filtre(Filtre f) {
        for (Long valor : new Long[]{f.collectiuId(), f.municipiId(), f.tipusCentreId(), f.serveiId()}) {
            if (valor != null) id(valor);
        }
    }

    // ------------------------------------------------------------------ formularis d'administració

    /** Text obligatori: no pot estar buit ni passar de la mida de la columna. Torna el text sense espais als extrems. */
    static String obligatori(String text, String camp, int maxim) {
        if (text == null || text.isBlank()) {
            throw new ParametreInvalidException("El camp «" + camp + "» és obligatori");
        }
        return opcional(text, camp, maxim);
    }

    /** Text opcional: null o buit valen null. */
    static String opcional(String text, String camp, int maxim) {
        if (text == null || text.isBlank()) {
            return null;
        }
        String net = text.trim();
        if (net.length() > maxim) {
            throw new ParametreInvalidException("El camp «" + camp + "» no pot passar de " + maxim + " caràcters");
        }
        return net;
    }

    static void idOpcional(Long id) {
        if (id != null) id(id);
    }

    static String correu(String correu) {
        String net = obligatori(correu, "correu", 200).toLowerCase();
        if (!CORREU.matcher(net).matches()) {
            throw new ParametreInvalidException("El correu no té un format vàlid");
        }
        return net;
    }

    static void contrasenya(String contrasenya) {
        if (contrasenya == null || contrasenya.length() < CONTRASENYA_MINIMA) {
            throw new ParametreInvalidException(
                    "La contrasenya ha de tindre almenys " + CONTRASENYA_MINIMA + " caràcters");
        }
        if (contrasenya.length() > 72) {   // BCrypt només té en compte els 72 primers bytes
            throw new ParametreInvalidException("La contrasenya no pot passar de 72 caràcters");
        }
    }

    static List<Long> ids(List<Long> ids) {
        if (ids == null) {
            return List.of();
        }
        for (Long id : ids) {
            if (id == null) throw new ParametreInvalidException("Hi ha un id buit a la llista");
            id(id);
        }
        return ids.stream().distinct().toList();
    }

    static boolean activacio(Activacio a) {
        if (a == null || a.actiu() == null) throw new ParametreInvalidException("Falta el camp «actiu» (true o false)");
        return a.actiu();
    }

    /** Data AAAA-MM-DD o null. */
    static String data(String text, String camp) {
        String net = opcional(text, camp, 10);
        if (net == null) return null;
        try {
            return java.time.LocalDate.parse(net).toString();
        } catch (java.time.format.DateTimeParseException e) {
            throw new ParametreInvalidException("El camp «" + camp + "» ha de ser una data AAAA-MM-DD");
        }
    }

    static VacantDades vacant(VacantDades d) {
        if (d == null) throw new ParametreInvalidException("Falten les dades de la vacant");
        if (d.categoriaId() == null) throw new ParametreInvalidException("El camp «lloc de treball» és obligatori");
        id(d.categoriaId());
        idOpcional(d.municipiId());
        idOpcional(d.entitatId());
        idOpcional(d.centreId());
        if (d.places() != null && d.places() <= 0) throw new ParametreInvalidException("Les places han de ser positives");
        return new VacantDades(obligatori(d.titol(), "títol", 200), opcional(d.descripcio(), "descripció", 4000),
                d.categoriaId(), d.municipiId(), d.entitatId(), d.centreId(), d.places(),
                opcional(d.contacte(), "contacte", 250), data(d.dataLimit(), "data límit"));
    }

    static CentreDades centre(CentreDades d) {
        if (d == null) throw new ParametreInvalidException("Falten les dades del centre");
        if ((d.latitud() == null) != (d.longitud() == null)) {
            throw new ParametreInvalidException("La latitud i la longitud van juntes: les dues o cap");
        }
        if (d.latitud() != null) {
            if (d.latitud() < -90 || d.latitud() > 90 || d.longitud() < -180 || d.longitud() > 180) {
                throw new ParametreInvalidException("El punt està fora de rang");
            }
            if (d.latitud() == 0 && d.longitud() == 0) {
                throw new ParametreInvalidException("El punt (0, 0) no és vàlid: deixeu-lo buit si no el sabeu");
            }
        }
        for (Long id : new Long[]{d.tipusId(), d.titularId(), d.gestorId(), d.municipiId()}) idOpcional(id);
        return new CentreDades(obligatori(d.nom(), "nom", 200), d.tipusId(), d.titularId(), d.gestorId(),
                opcional(d.adreca(), "adreça", 250), d.municipiId(), opcional(d.codiPostal(), "codi postal", 10),
                d.latitud(), d.longitud());
    }

    static EntitatDades entitat(EntitatDades d) {
        if (d == null) throw new ParametreInvalidException("Falten les dades de l'entitat");
        idOpcional(d.formaJuridicaId());
        idOpcional(d.municipiId());
        return new EntitatDades(obligatori(d.nom(), "nom", 200), d.formaJuridicaId(),
                opcional(d.sector(), "sector", 40), opcional(d.adreca(), "adreça", 250), d.municipiId(),
                opcional(d.codiPostal(), "codi postal", 10));
    }

    static ServeiDades servei(ServeiDades d) {
        if (d == null) throw new ParametreInvalidException("Falten les dades del servei");
        return new ServeiDades(obligatori(d.nom(), "nom", 250), opcional(d.descripcio(), "descripció", 4000),
                opcional(d.modalitat(), "modalitat", 30), opcional(d.viaAcces(), "via d'accés", 4000),
                opcional(d.cobertura(), "cobertura", 4000), opcional(d.observacions(), "observacions", 4000),
                ids(d.collectiuIds()));
    }
}
