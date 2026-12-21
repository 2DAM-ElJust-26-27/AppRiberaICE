package ribera.model;

/** Resposta del login i del registre: el token per a les peticions següents i qui és l'usuari. */
public record Sessio(String token, Usuari usuari) {
}
