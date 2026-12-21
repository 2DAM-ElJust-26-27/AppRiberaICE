package ribera.model.peticio;

/** Cos per a crear o modificar una entitat. */
public record EntitatDades(String nom, Long formaJuridicaId, String sector, String adreca,
                           Long municipiId, String codiPostal) {
}
