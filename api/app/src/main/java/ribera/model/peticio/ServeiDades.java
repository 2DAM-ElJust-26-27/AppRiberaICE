package ribera.model.peticio;

import java.util.List;

/** Cos per a crear o modificar un servei. collectiuIds substituïx la llista sencera. */
public record ServeiDades(String nom, String descripcio, String modalitat, String viaAcces,
                          String cobertura, String observacions, List<Long> collectiuIds) {
}
