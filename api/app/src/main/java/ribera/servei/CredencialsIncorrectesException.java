package ribera.servei;

/** Correu o contrasenya incorrectes, o compte desactivat. L'API respon 401. */
public class CredencialsIncorrectesException extends RuntimeException {
    public CredencialsIncorrectesException(String missatge) {
        super(missatge);
    }
}
