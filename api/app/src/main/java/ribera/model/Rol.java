package ribera.model;

/**
 * Rols de l'aplicació. El nom és el que es guarda a la columna usuari.rol i el que porta el token.
 */
public enum Rol {
    /** Ho gestiona tot, també els usuaris. */
    ADMIN_PLATAFORMA,
    /** Els centres del seu municipi. */
    ADMIN_AJUNTAMENT,
    /** La seua entitat, els centres que té o gestiona i els serveis que presta. */
    ADMIN_ENTITAT,
    /** Persona que busca feina: compte propi, sense administració. */
    BUSCADOR_OCUPACIO;

    /** Rol a partir del text de la petició o de la BD. Llança ParametreInvalid si no existix. */
    public static Rol de(String text) {
        if (text != null) {
            for (Rol r : values()) {
                if (r.name().equalsIgnoreCase(text.trim())) {
                    return r;
                }
            }
        }
        throw new IllegalArgumentException("Rol desconegut: " + text);
    }

    public boolean esAdmin() {
        return this != BUSCADOR_OCUPACIO;
    }
}
