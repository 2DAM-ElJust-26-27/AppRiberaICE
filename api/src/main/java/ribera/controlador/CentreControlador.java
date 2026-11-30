package ribera.controlador;

import io.javalin.Javalin;
import io.javalin.http.Context;
import ribera.model.Filtre;
import ribera.servei.CentreServei;

/**
 * Rutes HTTP dels centres. Llig la petició, crida el servei i torna el JSON.
 *
 *   GET /api/centres?servei=&collectiu=&municipi=&tipus=   (tots els filtres opcionals i combinables)
 *   GET /api/centres/{id}
 */
public class CentreControlador {

    private final CentreServei servei;

    public CentreControlador(CentreServei servei) {
        this.servei = servei;
    }

    public void registra(Javalin app) {
        app.get("/api/centres", this::llista);
        app.get("/api/centres/{id}", this::fitxa);
    }

    private void llista(Context ctx) throws Exception {
        Filtre filtre = new Filtre(
                Parametres.opcional(ctx, "collectiu"),
                Parametres.opcional(ctx, "municipi"),
                Parametres.opcional(ctx, "tipus"),
                Parametres.opcional(ctx, "servei"));
        ctx.json(servei.llista(filtre));
    }

    private void fitxa(Context ctx) throws Exception {
        ctx.json(servei.fitxa(Parametres.id(ctx)));
    }
}
