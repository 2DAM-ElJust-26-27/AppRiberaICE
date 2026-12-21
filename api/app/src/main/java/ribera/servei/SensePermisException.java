package ribera.servei;

/** L'usuari té sessió però no pot fer això (rol o àmbit equivocat). L'API respon 403. */
public class SensePermisException extends RuntimeException {
    public SensePermisException(String missatge) {
        super(missatge);
    }
}
