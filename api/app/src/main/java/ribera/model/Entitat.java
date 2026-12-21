package ribera.model;

import java.util.List;

/**
 * Organització que presta serveis o és titular/gestora de centres.
 * Les llistes només s'omplin a la fitxa (a la llista general valen null i no ixen al JSON).
 */
public record Entitat(
        Long id,
        String codi,
        String nom,
        Referencia formaJuridica,
        String sector,
        String adreca,
        Referencia municipi,
        String codiPostal,
        List<Contacte> contactes,
        List<Horari> horaris,
        List<Referencia> serveis,
        List<Referencia> centres,
        /** Només a l'administració (a la consulta pública val null i no ix al JSON). */
        Boolean actiu) {

    /** La mateixa entitat amb les dades de la fitxa afegides. */
    public Entitat ambDetall(List<Contacte> contactes, List<Horari> horaris,
                             List<Referencia> serveis, List<Referencia> centres) {
        return new Entitat(id, codi, nom, formaJuridica, sector, adreca, municipi, codiPostal,
                contactes, horaris, serveis, centres, actiu);
    }

    /** La mateixa entitat amb l'estat (per a l'administració). */
    public Entitat ambActiu(Boolean actiu) {
        return new Entitat(id, codi, nom, formaJuridica, sector, adreca, municipi, codiPostal,
                contactes, horaris, serveis, centres, actiu);
    }
}
