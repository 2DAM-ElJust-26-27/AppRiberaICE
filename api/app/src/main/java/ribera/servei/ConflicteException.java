package ribera.servei;

/** L'operació xoca amb les dades que ja hi ha (correu repetit, registres relacionats...). L'API respon 409. */
public class ConflicteException extends RuntimeException {
    public ConflicteException(String missatge) {
        super(missatge);
    }
}
