package ribera.model;

/** Un municipi i la seua comarca (la comarca porta codi i nom). */
public record Municipi(Long id, String codi, String nom, Referencia comarca) {
}
