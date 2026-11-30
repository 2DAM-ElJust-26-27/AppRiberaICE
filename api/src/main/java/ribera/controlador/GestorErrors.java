package ribera.controlador;

import io.javalin.Javalin;
import io.javalin.http.HttpResponseException;
import ribera.servei.NoTrobatException;
import ribera.servei.ParametreInvalidException;

import java.util.Map;

/**
 * Convertix les excepcions en respostes del contracte. Sempre JSON: {"error": "missatge"}.
 *
 *   400  paràmetre no vàlid       404  no existeix       500  error intern (sense detalls)
 */
public class GestorErrors {

    private GestorErrors() {
    }

    public static void registra(Javalin app) {
        app.exception(ParametreInvalidException.class, (e, ctx) ->
                ctx.status(400).json(Map.of("error", e.getMessage())));

        app.exception(NoTrobatException.class, (e, ctx) ->
                ctx.status(404).json(Map.of("error", e.getMessage())));

        app.exception(Exception.class, (e, ctx) -> {
            // Respostes que genera el mateix Javalin (per exemple, una ruta que no existeix)
            if (e instanceof HttpResponseException resposta) {
                ctx.status(resposta.getStatus()).json(Map.of("error", resposta.getMessage()));
                return;
            }
            // Qualsevol altra cosa (la BD no respon, un error de programació...):
            // ho apuntem al registre del servidor, però a l'usuari no li donem detalls interns.
            System.err.println("Error intern a " + ctx.path() + ": " + e);
            ctx.status(500).json(Map.of("error", "Error intern del servidor. Torna-ho a provar més tard."));
        });

        // Ruta que no existeix (/api/res): Javalin respon en text; el passem a JSON com la resta
        app.error(404, ctx -> {
            String tipus = ctx.res().getContentType();
            if (tipus == null || !tipus.contains("json")) {
                ctx.json(Map.of("error", "Aquesta ruta no existeix"));
            }
        });
    }
}
