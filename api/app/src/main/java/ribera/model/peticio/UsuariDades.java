package ribera.model.peticio;

/**
 * Cos per a crear o modificar un usuari (només l'admin de plataforma).
 * En modificar, una contrasenya buida vol dir «no la canvies».
 */
public record UsuariDades(String nom, String correu, String contrasenya, String rol,
                          Long municipiId, Long entitatId, Boolean actiu) {
}
