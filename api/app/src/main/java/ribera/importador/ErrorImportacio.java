package ribera.importador;

/**
 * Error en les dades d'un fitxer. Diu el fitxer i el camí exacte del camp, per exemple:
 *   serveis.json · serveis[10].prestacions[0].centres[0].centre_codi: codi desconegut CEN99
 */
public class ErrorImportacio extends RuntimeException {
    public ErrorImportacio(String fitxer, String cami, String missatge) {
        super(fitxer + " · " + cami + ": " + missatge);
    }
}
