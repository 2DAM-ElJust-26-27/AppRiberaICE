package ribera.controlador;

import io.javalin.http.Context;
import ribera.servei.ParametreInvalidException;

/** Llegeix els paràmetres de l'adreça i els convertix en números. */
final class Parametres {

    private Parametres() {
    }

    /** L'{id} de la ruta (/api/centres/{id}). Si no és un número: 400. */
    static long id(Context ctx) {
        return numero(ctx.pathParam("id"), "id");
    }

    /** Paràmetre opcional (?municipi=7). Null si no hi és. */
    static Long opcional(Context ctx, String nom) {
        String valor = ctx.queryParam(nom);
        return (valor == null || valor.isBlank()) ? null : numero(valor, nom);
    }

    private static long numero(String valor, String nom) {
        try {
            return Long.parseLong(valor.trim());
        } catch (NumberFormatException e) {
            throw new ParametreInvalidException("El paràmetre «" + nom + "» ha de ser un número");
        }
    }
}
