package ribera.model;

import java.util.List;

/** Una entitat presta un servei en uns centres (la llista pot ser buida: ubicació desconeguda). */
public record Prestacio(Referencia entitat, List<Referencia> centres, List<Horari> horaris) {

    /** En la respuesta REST los horarios siguen en la ficha del servicio. */
    public Prestacio(Referencia entitat, List<Referencia> centres) {
        this(entitat, centres, null);
    }
}
