package ribera.model;

/**
 * Filtres de les llistes de serveis i de centres. Un camp null vol dir «qualsevol».
 * Es combinen tots i es resolen a PostgreSQL: salut mental greu + Cullera
 * torna només els serveis que complixen les dues coses (en aquestes dades, cap).
 */
public record Filtre(Long collectiuId, Long municipiId, Long tipusCentreId, Long serveiId) {

    public static Filtre cap() {
        return new Filtre(null, null, null, null);
    }
}
