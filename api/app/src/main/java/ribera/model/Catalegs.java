package ribera.model;

import java.util.List;

/** Llistes per als desplegables dels formularis d'administració. */
public record Catalegs(
        List<Referencia> municipis,
        List<Referencia> tipusCentre,
        List<Referencia> formesJuridiques,
        List<Referencia> collectius,
        List<Referencia> categoriesOcupacio) {
}
