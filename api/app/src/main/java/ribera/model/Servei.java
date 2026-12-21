package ribera.model;

import java.util.List;

/**
 * Servei social o comunitari.
 *
 * A la llista de l'API porta collectius, municipis i tipusCentre (l'assistent en calcula les opcions).
 * A la fitxa porta contactes, horaris i prestacions (qui el presta i on).
 * L'importador omple collectius, contactes, horaris i prestacions amb codis.
 */
public record Servei(
        Long id,
        String codi,
        String nom,
        String descripcio,
        String modalitat,
        String viaAcces,
        String cobertura,
        String observacions,
        List<Referencia> collectius,
        List<Referencia> municipis,
        List<Referencia> tipusCentre,
        List<Contacte> contactes,
        List<Horari> horaris,
        List<Prestacio> prestacions,
        /** Només a l'administració (a la consulta pública val null i no ix al JSON). */
        Boolean actiu) {

    /** Per a la llista: el servei amb on es fa i per a qui és. */
    public Servei ambUbicacions(List<Referencia> collectius, List<Referencia> municipis, List<Referencia> tipusCentre) {
        return new Servei(id, codi, nom, descripcio, modalitat, viaAcces, cobertura, observacions,
                collectius, municipis, tipusCentre, contactes, horaris, prestacions, actiu);
    }

    /** Per a la fitxa: el servei amb contactes, horaris i prestacions. */
    public Servei ambDetall(List<Referencia> collectius, List<Contacte> contactes, List<Horari> horaris,
                            List<Prestacio> prestacions) {
        return new Servei(id, codi, nom, descripcio, modalitat, viaAcces, cobertura, observacions,
                collectius, municipis, tipusCentre, contactes, horaris, prestacions, actiu);
    }

    /** El mateix servei amb l'estat (per a l'administració). */
    public Servei ambActiu(Boolean actiu) {
        return new Servei(id, codi, nom, descripcio, modalitat, viaAcces, cobertura, observacions,
                collectius, municipis, tipusCentre, contactes, horaris, prestacions, actiu);
    }
}
