package ribera.model;

/**
 * Enllaç a un altre registre: un municipi, un tipus de centre, una entitat...
 *
 * - A l'API porta l'id i el nom, perquè l'app puga mostrar-lo i obrir la seua fitxa.
 * - A l'importador porta el codi del fitxer (MUN07, ENT02...), que encara no sabem a quin id correspon.
 */
public record Referencia(Long id, String codi, String nom) {

    /** Referència llegida d'un fitxer: només coneixem el codi. Null si no hi ha codi. */
    public static Referencia perCodi(String codi) {
        return codi == null ? null : new Referencia(null, codi, null);
    }

    /** Referència llegida de la base de dades. Null si l'id és null (per exemple, un centre sense gestor). */
    public static Referencia perId(Long id, String nom) {
        return id == null ? null : new Referencia(id, null, nom);
    }
}
