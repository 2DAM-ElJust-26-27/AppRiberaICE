package ribera.model.peticio;

import java.util.List;

/** Cos per a crear una prestació (servei + centres) o canviar-ne els centres (serveiId s'ignora). */
public record PrestacioDades(Long serveiId, List<Long> centreIds) {
}
