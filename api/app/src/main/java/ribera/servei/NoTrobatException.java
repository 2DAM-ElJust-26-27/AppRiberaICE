package ribera.servei;

/** El registre demanat no existeix. El controlador la convertix en un 404. */
public class NoTrobatException extends RuntimeException {
    public NoTrobatException(String missatge) {
        super(missatge);
    }
}
