package ribera.model;

import java.util.List;

/**
 * Lloc físic on es fan serveis. La latitud i la longitud poden ser null:
 * hi ha centres sense punt conegut i no posem mai (0,0).
 */
public record Centre(
        Long id,
        String codi,
        String nom,
        Referencia tipus,
        Referencia titular,
        Referencia gestor,
        String adreca,
        Referencia municipi,
        String codiPostal,
        Double latitud,
        Double longitud,
        String precisioPunt,
        List<Contacte> contactes,
        List<Horari> horaris,
        List<Referencia> serveis,
        /** Només a l'administració (a la consulta pública val null i no ix al JSON). */
        Boolean actiu) {

    public boolean teUbicacio() {
        return latitud != null && longitud != null;
    }

    /** El mateix centre amb les dades de la fitxa afegides. */
    public Centre ambDetall(List<Contacte> contactes, List<Horari> horaris, List<Referencia> serveis) {
        return new Centre(id, codi, nom, tipus, titular, gestor, adreca, municipi, codiPostal,
                latitud, longitud, precisioPunt, contactes, horaris, serveis, actiu);
    }

    /** El mateix centre amb l'estat (per a l'administració). */
    public Centre ambActiu(Boolean actiu) {
        return new Centre(id, codi, nom, tipus, titular, gestor, adreca, municipi, codiPostal,
                latitud, longitud, precisioPunt, contactes, horaris, serveis, actiu);
    }
}
