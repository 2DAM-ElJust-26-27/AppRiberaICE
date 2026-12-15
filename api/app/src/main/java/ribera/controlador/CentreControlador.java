package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.servei.CentreServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Rutes HTTP dels centres. Llig la petició, crida el servei i torna l'objecte:
 * Spring (Jackson) el convertix en JSON.
 *
 *   GET /api/centres?servei=&collectiu=&municipi=&tipus=   (tots els filtres opcionals i combinables)
 *   GET /api/centres/{id}
 */
@RestController
@RequestMapping("/api/centres")
@Tag(name = "Centres", description = "Llocs físics on es presten els serveis")
public class CentreControlador {

    private final CentreServei servei;

    public CentreControlador(CentreServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista de centres",
            description = "Tots els filtres són opcionals i es poden combinar. Sense resultats torna [] (200).")
    public List<Centre> llista(
            @Parameter(description = "Id d'un servei") @RequestParam(name = "servei", required = false) Long serveiId,
            @Parameter(description = "Id d'un col·lectiu") @RequestParam(name = "collectiu", required = false) Long collectiu,
            @Parameter(description = "Id d'un municipi") @RequestParam(name = "municipi", required = false) Long municipi,
            @Parameter(description = "Id d'un tipus de centre") @RequestParam(name = "tipus", required = false) Long tipus)
            throws SQLException {
        return servei.llista(new Filtre(collectiu, municipi, tipus, serveiId));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Fitxa d'un centre", description = "Amb contactes, horaris i serveis que s'hi fan.")
    public Centre fitxa(@PathVariable("id") long id) throws SQLException {
        return servei.fitxa(id);
    }
}
