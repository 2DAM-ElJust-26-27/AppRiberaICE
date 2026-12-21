package ribera.model;

/**
 * Oferta de feina. La publica un ajuntament (sense entitat, al seu municipi) o una entitat.
 * Només la veuen els buscadors d'ocupació amb sessió (a Kevin) i l'administració.
 */
public record Vacant(
        Long id,
        String titol,
        String descripcio,
        Referencia categoria,
        Referencia municipi,
        Referencia entitat,
        Referencia centre,
        Integer places,
        String contacte,
        /** Data límit en format AAAA-MM-DD, o null si no en té. */
        String dataLimit,
        /** Només a l'administració. */
        Boolean actiu) {
}
