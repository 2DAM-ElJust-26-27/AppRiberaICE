package ribera.controlador;

import io.javalin.Javalin;
import io.javalin.http.Context;
import ribera.servei.EntitatServei;

/**
 * Rutes HTTP de les entitats.
 *
 *   GET /api/entitats
 *   GET /api/entitats/{id}
 */
public class EntitatControlador {

    private final EntitatServei servei;

    public EntitatControlador(EntitatServei servei) {
        this.servei = servei;
    }

    public void registra(Javalin app) {
        app.get("/api/entitats", this::llista);
        app.get("/api/entitats/{id}", this::fitxa);
    }

    private void llista(Context ctx) throws Exception {
        ctx.json(servei.llista());
    }

    private void fitxa(Context ctx) throws Exception {
        ctx.json(servei.fitxa(Parametres.id(ctx)));
    }
}
