package ribera.controlador;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.NoHandlerFoundException;
import org.springframework.web.servlet.resource.NoResourceFoundException;
import ribera.servei.NoTrobatException;
import ribera.servei.ParametreInvalidException;

import java.sql.SQLException;
import java.util.Map;

/**
 * Convertix les excepcions en respostes del contracte. Sempre JSON: {"error": "missatge"}.
 *
 *   400  paràmetre no vàlid        404  no existeix (registre o ruta)
 *   503  la base de dades no respon (sense detalls interns)
 *   500  qualsevol altre error inesperat (sense detalls interns)
 */
@RestControllerAdvice
public class ErrorsHttp {

    private static final Logger registre = LoggerFactory.getLogger(ErrorsHttp.class);

    @ExceptionHandler(ParametreInvalidException.class)
    public ResponseEntity<Map<String, String>> parametreInvalid(ParametreInvalidException e) {
        return error(HttpStatus.BAD_REQUEST, e.getMessage());
    }

    /** /api/centres/abc o ?municipi=Cullera: Spring no pot convertir el text en número. */
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<Map<String, String>> tipusIncorrecte(MethodArgumentTypeMismatchException e) {
        return error(HttpStatus.BAD_REQUEST, "El paràmetre «" + e.getName() + "» ha de ser un número");
    }

    @ExceptionHandler(NoTrobatException.class)
    public ResponseEntity<Map<String, String>> noTrobat(NoTrobatException e) {
        return error(HttpStatus.NOT_FOUND, e.getMessage());
    }

    /** Una ruta que no existeix (/api/res). */
    @ExceptionHandler({NoResourceFoundException.class, NoHandlerFoundException.class})
    public ResponseEntity<Map<String, String>> rutaInexistent(Exception e) {
        return error(HttpStatus.NOT_FOUND, "Aquesta ruta no existeix");
    }

    /** L'API només llig: un POST, PUT o DELETE no està permés. */
    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ResponseEntity<Map<String, String>> metodeNoPermes(HttpRequestMethodNotSupportedException e) {
        return error(HttpStatus.METHOD_NOT_ALLOWED, "Mètode no permés: l'API només accepta GET");
    }

    /** La BD no respon o la consulta falla: ho apuntem al registre, però a l'usuari no li donem detalls. */
    @ExceptionHandler({SQLException.class, DataAccessException.class})
    public ResponseEntity<Map<String, String>> baseDades(Exception e) {
        registre.error("Error d'accés a dades", e);
        return error(HttpStatus.SERVICE_UNAVAILABLE, "El servei no està disponible ara mateix. Torna-ho a provar més tard.");
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, String>> inesperat(Exception e) {
        registre.error("Error intern", e);
        return error(HttpStatus.INTERNAL_SERVER_ERROR, "Error intern del servidor. Torna-ho a provar més tard.");
    }

    private static ResponseEntity<Map<String, String>> error(HttpStatus estat, String missatge) {
        return ResponseEntity.status(estat).body(Map.of("error", missatge));
    }
}
