package ribera.model;

import java.util.List;

/** Una entitat presta un servei en uns centres (la llista pot ser buida: ubicació desconeguda). */
public record Prestacio(Referencia entitat, List<Referencia> centres) {
}
