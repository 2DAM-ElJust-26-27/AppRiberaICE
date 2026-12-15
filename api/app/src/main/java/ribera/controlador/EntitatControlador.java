package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Entitat;
import ribera.servei.EntitatServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Rutes HTTP de les entitats.
 *
 *   GET /api/entitats
 *   GET /api/entitats/{id}
 */
@RestController
@RequestMapping("/api/entitats")
@Tag(name = "Entitats", description = "Organitzacions que tenen, gestionen o presten serveis")
public class EntitatControlador {

    private final EntitatServei servei;

    public EntitatControlador(EntitatServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista d'entitats")
    public List<Entitat> llista() throws SQLException {
        return servei.llista();
    }

    @GetMapping("/{id}")
    @Operation(summary = "Fitxa d'una entitat", description = "Amb contactes, horaris, serveis i centres.")
    public Entitat fitxa(@PathVariable("id") long id) throws SQLException {
        return servei.fitxa(id);
    }
}
