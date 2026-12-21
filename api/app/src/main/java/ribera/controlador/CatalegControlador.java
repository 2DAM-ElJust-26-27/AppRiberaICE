package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Catalegs;
import ribera.servei.CatalegServei;

import java.sql.SQLException;

/** GET /api/catalegs: municipis, tipus de centre, formes jurídiques i col·lectius (públic). */
@RestController
@Tag(name = "Catàlegs")
public class CatalegControlador {

    private final CatalegServei servei;

    public CatalegControlador(CatalegServei servei) {
        this.servei = servei;
    }

    @GetMapping("/api/catalegs")
    @Operation(summary = "Llistes per als desplegables dels formularis")
    public Catalegs catalegs() throws SQLException {
        return servei.tots();
    }
}
