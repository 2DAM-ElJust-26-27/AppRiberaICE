package ribera.servei;

/** Massa logins incorrectes seguits. L'API respon 429 i diu quants segons cal esperar. */
public class MassaIntentsException extends RuntimeException {

    private final long segons;

    public MassaIntentsException(long segons) {
        super("Massa intents. Torna-ho a provar d'ací a " + (segons + 59) / 60 + " min");
        this.segons = segons;
    }

    public long segons() {
        return segons;
    }
}
