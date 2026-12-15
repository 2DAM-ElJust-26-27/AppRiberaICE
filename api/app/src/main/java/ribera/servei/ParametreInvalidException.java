package ribera.servei;

/** Un paràmetre de la petició no és vàlid (un id negatiu, un text on va un número...). Es convertix en un 400. */
public class ParametreInvalidException extends IllegalArgumentException {
    public ParametreInvalidException(String missatge) {
        super(missatge);
    }
}
