package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Filtre;
import ribera.model.Servei;
import ribera.servei.ServeiServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Rutes HTTP dels serveis.
 *
 *   GET /api/serveis?collectiu=&municipi=&tipus=   (tots els filtres opcionals i combinables)
 *   GET /api/serveis/{id}
 */
@RestController
@RequestMapping("/api/serveis")
@Tag(name = "Serveis", description = "Serveis socials i qui els presta")
public class ServeiControlador {

    private final ServeiServei servei;

    public ServeiControlador(ServeiServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista de serveis",
            description = "Cada servei porta per a qui és, on es fa i en quin tipus de centre (per a l'assistent Kevin).")
    public List<Servei> llista(
            @Parameter(description = "Id d'un col·lectiu") @RequestParam(name = "collectiu", required = false) Long collectiu,
            @Parameter(description = "Id d'un municipi") @RequestParam(name = "municipi", required = false) Long municipi,
            @Parameter(description = "Id d'un tipus de centre") @RequestParam(name = "tipus", required = false) Long tipus)
            throws SQLException {
        return servei.llista(new Filtre(collectiu, municipi, tipus, null));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Fitxa d'un servei", description = "Amb col·lectius, contactes, horaris i prestacions.")
    public Servei fitxa(@PathVariable("id") long id) throws SQLException {
        return servei.fitxa(id);
    }
}
