package ribera.importador;

import ribera.model.Cataleg;
import ribera.model.Centre;
import ribera.model.Contacte;
import ribera.model.Entitat;
import ribera.model.Horari;
import ribera.model.Municipi;
import ribera.model.Prestacio;
import ribera.model.Referencia;
import ribera.model.Servei;
import ribera.repositori.FillsRepositori.Pare;
import ribera.repositori.ImportacioRepositori;

import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Aplicació de consola que carrega els fitxers del Sprint 1. És independent de l'API (no arranca Spring):
 *
 *   java -Dloader.main=ribera.importador.Importador -cp api.jar \
 *        org.springframework.boot.loader.launch.PropertiesLauncher ../dades/sprint-1 ../dades/complements [--torna-a-carregar]
 *
 * Està separada en tres parts:
 *   - Lectors (LectorCsv, LectorXml, LectorJson): fitxer → entitats del model (les mateixes que l'API).
 *   - Importador (aquesta classe): l'ordre de càrrega, els codis → id i la transacció.
 *   - ImportacioRepositori: l'SQL.
 *
 * Si la mateixa versió del paquet ja està carregada, no fa res (els canvis de l'administració es conserven).
 * Amb --torna-a-carregar actualitza en lloc de duplicar.
 * Tot va en una transacció: si un fitxer té un error, no es guarda res i es pot tornar a provar.
 */
public class Importador {

    private static final String PAQUET = "ribera-sprint1";
    private static final int VERSIO = 3;

    private final Connection connexio;
    private final ImportacioRepositori repo;
    private final Path dades;
    private final Path complements;

    // Codi del fitxer → id a la base de dades (per resoldre les referències)
    private final Map<String, Long> catalegs = new HashMap<>();
    private final Map<String, Long> comarques = new HashMap<>();
    private final Map<String, Long> municipis = new HashMap<>();
    private final Map<String, Long> entitats = new HashMap<>();
    private final Map<String, Long> centres = new HashMap<>();

    private int nous = 0;
    private int actualitzats = 0;

    /** Paràmetre per a tornar a carregar el paquet encara que ja estiga carregat. */
    public static final String TORNA_A_CARREGAR = "--torna-a-carregar";

    public static void main(String[] args) throws Exception {
        boolean forcat = List.of(args).contains(TORNA_A_CARREGAR);
        List<String> camins = List.of(args).stream().filter(a -> !a.startsWith("--")).toList();
        Path dades = Path.of(camins.size() > 0 ? camins.get(0) : "../dades/sprint-1");
        Path complements = Path.of(camins.size() > 1 ? camins.get(1) : "../dades/complements");

        // L'importador no arranca Spring: obri una connexió JDBC normal amb les mateixes variables que l'API
        try (Connection c = DriverManager.getConnection(entorn("BD_URL"), entorn("BD_USUARI"), entorn("BD_CONTRASENYA"))) {
            // Docker l'executa a cada arrancada. Si aquesta versió del paquet ja està carregada, no la
            // tornem a aplicar: així no es perden els canvis fets des de l'administració.
            if (!forcat && new ImportacioRepositori(c).versioCarregada(PAQUET) == VERSIO) {
                System.out.println("El paquet " + PAQUET + " (versió " + VERSIO + ") ja està carregat: no es toca res. "
                        + "Per a tornar-lo a carregar: " + TORNA_A_CARREGAR);
                return;
            }
            Importador importador = new Importador(c, dades, complements);
            importador.importa();
            System.out.println(importador.resum());
        } catch (ErrorImportacio e) {
            System.err.println("No s'ha importat res. Error a les dades: " + e.getMessage());
            System.exit(1);
        }
    }

    private static String entorn(String nom) {
        String valor = System.getenv(nom);
        if (valor == null || valor.isBlank()) {
            throw new IllegalStateException("Falta la variable d'entorn " + nom);
        }
        return valor;
    }

    public Importador(Connection connexio, Path dades, Path complements) {
        this.connexio = connexio;
        this.repo = new ImportacioRepositori(connexio);
        this.dades = dades;
        this.complements = complements;
    }

    /** Llig tots els fitxers i els guarda en una sola transacció. */
    public void importa() throws Exception {
        // Primer llegim tots els fitxers: si un no es pot llegir, no hem tocat la base de dades
        List<Cataleg> llistaCatalegs = LectorCsv.catalegs(dades.resolve("catalegs.csv"));
        List<Municipi> llistaMunicipis = LectorCsv.territori(dades.resolve("territori.csv"));
        List<Entitat> llistaEntitats = LectorXml.entitats(dades.resolve("entitats.xml"));
        List<Centre> llistaCentres = LectorJson.centres(dades.resolve("centres.json"));
        List<Servei> llistaServeis = LectorJson.serveis(dades.resolve("serveis.json"));
        List<Centre> punts = LectorCsv.punts(complements.resolve("punts-centres.csv"));

        connexio.setAutoCommit(false);
        try {
            repo.paquet(PAQUET, VERSIO);
            // L'ordre importa: un centre necessita que ja existisquen el seu municipi i les seues entitats
            desaCatalegs(llistaCatalegs);
            desaTerritori(llistaMunicipis);
            desaEntitats(llistaEntitats);
            desaCentres(llistaCentres);
            desaServeis(llistaServeis);
            desaPunts(punts);
            connexio.commit();
        } catch (Exception e) {
            connexio.rollback();
            throw e;
        }
    }

    /** Text final: què s'ha creat, què s'ha actualitzat i quantes files hi ha. */
    public String resum() throws Exception {
        return "Importació acabada: " + nous + " registres nous, " + actualitzats + " actualitzats. "
                + "A la base de dades: " + repo.compta("entitat") + " entitats, "
                + repo.compta("centre") + " centres, " + repo.compta("servei") + " serveis.";
    }

    // ------------------------------------------------------------------ coordinació per fitxer

    private void desaCatalegs(List<Cataleg> llista) throws Exception {
        for (Cataleg cat : llista) {
            catalegs.put(cat.codi(), repo.cataleg(cat));
        }
    }

    private void desaTerritori(List<Municipi> llista) throws Exception {
        for (Municipi m : llista) {
            Referencia comarca = m.comarca();
            if (!comarques.containsKey(comarca.codi())) {
                Long id = repo.idDelCodi("comarca", comarca.codi());
                if (id == null) {
                    id = repo.insereixComarca(comarca.nom());
                    repo.registraCodi("comarca", comarca.codi(), id);
                } else {
                    repo.actualitzaComarca(id, comarca.nom());
                }
                comarques.put(comarca.codi(), id);
            }
            long comarcaId = comarques.get(comarca.codi());

            Long id = repo.idDelCodi("municipi", m.codi());
            if (id == null) {
                id = repo.insereixMunicipi(m.nom(), comarcaId);
                repo.registraCodi("municipi", m.codi(), id);
                nous++;
            } else {
                repo.actualitzaMunicipi(id, m.nom(), comarcaId);
                actualitzats++;
            }
            municipis.put(m.codi(), id);
        }
    }

    private void desaEntitats(List<Entitat> llista) throws Exception {
        for (int i = 0; i < llista.size(); i++) {
            Entitat e = llista.get(i);
            String cami = "entitat[" + i + "]";
            Long formaId = resol(catalegs, e.formaJuridica(), "entitats.xml", cami + ".forma_juridica_codi");
            Long municipiId = resol(municipis, e.municipi(), "entitats.xml", cami + ".municipi_codi");

            Long id = repo.idDelCodi("entitat", e.codi());
            if (id == null) {
                id = repo.insereixEntitat(e, formaId, municipiId);
                repo.registraCodi("entitat", e.codi(), id);
                nous++;
            } else {
                repo.actualitzaEntitat(id, e, formaId, municipiId);
                actualitzats++;
            }
            entitats.put(e.codi(), id);
            desaFills(Pare.ENTITAT, id, e.contactes(), e.horaris());
        }
    }

    private void desaCentres(List<Centre> llista) throws Exception {
        for (int i = 0; i < llista.size(); i++) {
            Centre ce = llista.get(i);
            String cami = "centres[" + i + "]";
            Long tipusId = resol(catalegs, ce.tipus(), "centres.json", cami + ".tipus_centre_codi");
            Long titularId = resol(entitats, ce.titular(), "centres.json", cami + ".titular_codi");
            Long gestorId = resol(entitats, ce.gestor(), "centres.json", cami + ".gestor_codi");
            Long municipiId = resol(municipis, ce.municipi(), "centres.json", cami + ".municipi_codi");

            Long id = repo.idDelCodi("centre", ce.codi());
            if (id == null) {
                id = repo.insereixCentre(ce, tipusId, titularId, gestorId, municipiId);
                repo.registraCodi("centre", ce.codi(), id);
                nous++;
            } else {
                repo.actualitzaCentre(id, ce, tipusId, titularId, gestorId, municipiId);
                actualitzats++;
            }
            centres.put(ce.codi(), id);
            desaFills(Pare.CENTRE, id, ce.contactes(), ce.horaris());
        }
    }

    private void desaServeis(List<Servei> llista) throws Exception {
        for (int i = 0; i < llista.size(); i++) {
            Servei s = llista.get(i);
            String cami = "serveis[" + i + "]";

            Long id = repo.idDelCodi("servei", s.codi());
            if (id == null) {
                id = repo.insereixServei(s);
                repo.registraCodi("servei", s.codi(), id);
                nous++;
            } else {
                repo.actualitzaServei(id, s);
                actualitzats++;
            }

            for (int j = 0; j < s.collectius().size(); j++) {
                Long collectiuId = resol(catalegs, s.collectius().get(j), "serveis.json", cami + ".collectius[" + j + "]");
                repo.serveiCollectiu(id, collectiuId);
            }
            // Los contactos siguen dependiendo del servicio; los horarios, de la prestación.
            desaContactes(Pare.SERVEI, id, s.contactes());

            // Prestació: quina entitat fa el servei i en quins centres
            for (int j = 0; j < s.prestacions().size(); j++) {
                Prestacio p = s.prestacions().get(j);
                String camiP = cami + ".prestacions[" + j + "]";
                Long entitatId = resol(entitats, p.entitat(), "serveis.json", camiP + ".entitat_codi");
                if (entitatId == null) {
                    // Un servei pot no tindre prestador conegut, però no inventem una prestació sense entitat
                    if (!p.horaris().isEmpty()) {
                        throw new ErrorImportacio("serveis.json", camiP + ".horaris",
                                "una prestació amb horaris necessita una entitat");
                    }
                    continue;
                }
                long prestacioId = repo.prestacio(id, entitatId);
                // Guardamos los horarios usando el ID real de la prestación recuperada.
                desaHoraris(Pare.PRESTACIO, prestacioId, p.horaris());
                for (int k = 0; k < p.centres().size(); k++) {
                    Long centreId = resol(centres, p.centres().get(k), "serveis.json",
                            camiP + ".centres[" + k + "].centre_codi");
                    if (centreId != null) {
                        repo.prestacioCentre(prestacioId, centreId);
                    }
                }
            }
        }
    }

    /** Coordenades documentades a dades/complements. Només omplin centres sense punt. */
    private void desaPunts(List<Centre> punts) throws Exception {
        for (int i = 0; i < punts.size(); i++) {
            Centre p = punts.get(i);
            Long centreId = resol(centres, Referencia.perCodi(p.codi()), "punts-centres.csv", "fila " + (i + 2) + ".codi");
            repo.puntSiNoEnTe(centreId, p.latitud(), p.longitud(), p.precisioPunt());
        }
    }

    private void desaFills(Pare pare, long id, List<Contacte> contactes, List<Horari> horaris) throws Exception {
        desaContactes(pare, id, contactes);
        desaHoraris(pare, id, horaris);
    }

    /** Delega la inserción de contactos en el repositorio. */
    private void desaContactes(Pare pare, long id, List<Contacte> contactes) throws Exception {
        for (int i = 0; i < contactes.size(); i++) {
            repo.contacte(pare, id, contactes.get(i), i);
        }
    }

    /** Delega la inserción de horarios en el repositorio usando su padre real. */
    private void desaHoraris(Pare pare, long id, List<Horari> horaris) throws Exception {
        for (int i = 0; i < horaris.size(); i++) {
            repo.horari(pare, id, horaris.get(i), i);
        }
    }

    // ------------------------------------------------------------------ resoldre codis

    /**
     * Converteix una referència per codi en l'id de la base de dades.
     * Sense referència → null (la dada és desconeguda). Codi que no existeix → error amb el camí exacte.
     */
    private static Long resol(Map<String, Long> mapa, Referencia ref, String fitxer, String cami) {
        if (ref == null || ref.codi() == null) return null;
        Long id = mapa.get(ref.codi());
        if (id == null) {
            throw new ErrorImportacio(fitxer, cami, "codi desconegut " + ref.codi());
        }
        return id;
    }
}
