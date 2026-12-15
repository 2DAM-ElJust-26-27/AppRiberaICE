package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import ribera.servei.SalutServei;

import java.sql.SQLException;
import java.util.Map;

/** GET /api/salut: l'API està viva i arriba a la base de dades. */
@RestController
@Tag(name = "Salut")
public class SalutControlador {

    private final SalutServei servei;

    public SalutControlador(SalutServei servei) {
        this.servei = servei;
    }

    @GetMapping("/api/salut")
    @Operation(summary = "Estat de l'API", description = "200 {\"estat\":\"correcte\"} o 503 si la BD no respon.")
    public Map<String, String> salut() throws SQLException {
        servei.comprova();
        return Map.of("estat", "correcte");
    }
}
