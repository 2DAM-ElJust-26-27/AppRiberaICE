package ribera.model.peticio;

/** Cos per a crear o modificar una vacant. dataLimit en format AAAA-MM-DD. */
public record VacantDades(String titol, String descripcio, Long categoriaId, Long municipiId, Long entitatId,
                          Long centreId, Integer places, String contacte, String dataLimit) {

    public VacantDades amb(Long municipi, Long entitat) {
        return new VacantDades(titol, descripcio, categoriaId, municipi, entitat, centreId, places, contacte, dataLimit);
    }
}
