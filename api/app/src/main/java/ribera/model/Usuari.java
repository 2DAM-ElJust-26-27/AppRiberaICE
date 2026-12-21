package ribera.model;

/**
 * Compte d'usuari tal com el veu l'API (mai porta la contrasenya).
 * municipi només el té l'admin d'ajuntament i entitat només l'admin d'entitat.
 */
public record Usuari(
        Long id,
        String nom,
        String correu,
        Rol rol,
        Referencia municipi,
        Referencia entitat,
        Boolean actiu) {
}
