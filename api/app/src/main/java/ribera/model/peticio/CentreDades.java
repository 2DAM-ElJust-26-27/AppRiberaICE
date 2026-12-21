package ribera.model.peticio;

/** Cos per a crear o modificar un centre. Latitud i longitud van juntes o no hi van. */
public record CentreDades(String nom, Long tipusId, Long titularId, Long gestorId, String adreca,
                          Long municipiId, String codiPostal, Double latitud, Double longitud) {

    /** Les mateixes dades amb un altre municipi (l'admin d'ajuntament sempre treballa al seu). */
    public CentreDades ambMunicipi(Long municipi) {
        return new CentreDades(nom, tipusId, titularId, gestorId, adreca, municipi, codiPostal, latitud, longitud);
    }

    /** Les mateixes dades amb un altre titular. */
    public CentreDades ambTitular(Long titular) {
        return new CentreDades(nom, tipusId, titular, gestorId, adreca, municipiId, codiPostal, latitud, longitud);
    }
}
