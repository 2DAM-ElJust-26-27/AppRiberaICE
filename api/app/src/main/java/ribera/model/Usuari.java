package ribera.model;

/**
 * Persona que administra. No porta la contrasenya, per poder tornar-lo com a JSON sense risc.
 *
 * - municipiId: només amb el rol AJUNTAMENT (el municipi que administra)
 * - entitatId: només amb el rol ENTITAT (l'entitat que administra)
 */
public record Usuari(String nom, Rol rol, Long municipiId, Long entitatId) {
}