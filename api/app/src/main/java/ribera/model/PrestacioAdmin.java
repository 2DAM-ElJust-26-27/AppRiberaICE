package ribera.model;

import java.util.List;

/** Una prestació vista des de l'administració: quin servei, quina entitat i en quins centres. */
public record PrestacioAdmin(Long id, Referencia servei, Referencia entitat, List<Referencia> centres) {
}
