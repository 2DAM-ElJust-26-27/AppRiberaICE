package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Vacant;
import ribera.servei.VacantServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Vacants per a Kevin (només buscadors d'ocupació amb sessió):
 *   GET /api/vacants?municipi=&categoria=
 *   GET /api/vacants/{id}
 */
@RestController
@RequestMapping("/api/vacants")
@Tag(name = "Vacants", description = "Ofertes de feina per als buscadors d'ocupació")
@SecurityRequirement(name = "token")
public class VacantControlador {

    private final VacantServei servei;

    public VacantControlador(VacantServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Vacants obertes", description = "Actives i no caducades. Filtres opcionals i combinables.")
    public List<Vacant> llista(@AuthenticationPrincipal Jwt token,
            @Parameter(description = "Id d'un municipi") @RequestParam(name = "municipi", required = false) Long municipi,
            @Parameter(description = "Id d'una categoria (lloc de treball)") @RequestParam(name = "categoria", required = false) Long categoria)
            throws SQLException {
        return servei.llista(UsuariToken.id(token), municipi, categoria);
    }

    @GetMapping("/{id}")
    @Operation(summary = "Fitxa d'una vacant")
    public Vacant fitxa(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id) throws SQLException {
        return servei.fitxa(UsuariToken.id(token), id);
    }
}
