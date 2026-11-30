package ribera.controlador;

import io.javalin.Javalin;
import io.javalin.http.Context;
import ribera.model.Filtre;
import ribera.servei.ServeiServei;

/**
 * Rutes HTTP dels serveis.
 *
 *   GET /api/serveis?collectiu=&municipi=&tipus=   (tots els filtres opcionals i combinables)
 *   GET /api/serveis/{id}
 */
public class ServeiControlador {

    private final ServeiServei servei;

    public ServeiControlador(ServeiServei servei) {
        this.servei = servei;
    }

    public void registra(Javalin app) {
        app.get("/api/serveis", this::llista);
        app.get("/api/serveis/{id}", this::fitxa);
    }

    private void llista(Context ctx) throws Exception {
        Filtre filtre = new Filtre(
                Parametres.opcional(ctx, "collectiu"),
                Parametres.opcional(ctx, "municipi"),
                Parametres.opcional(ctx, "tipus"),
                null);
        ctx.json(servei.llista(filtre));
    }

    private void fitxa(Context ctx) throws Exception {
        ctx.json(servei.fitxa(Parametres.id(ctx)));
    }
}
