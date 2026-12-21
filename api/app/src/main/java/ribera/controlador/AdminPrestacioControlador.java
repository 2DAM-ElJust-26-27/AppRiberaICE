package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.PrestacioAdmin;
import ribera.model.peticio.PrestacioDades;
import ribera.servei.PrestacioServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Administració: quins serveis presta una entitat i en quins centres.
 *   GET    /api/admin/entitats/{id}/prestacions
 *   POST   /api/admin/entitats/{id}/prestacions   {serveiId, centreIds}
 *   PUT    /api/admin/prestacions/{id}            {centreIds}
 *   DELETE /api/admin/prestacions/{id}
 */
@RestController
@Tag(name = "Admin · prestacions")
@SecurityRequirement(name = "token")
public class AdminPrestacioControlador {

    private final PrestacioServei servei;

    public AdminPrestacioControlador(PrestacioServei servei) {
        this.servei = servei;
    }

    @GetMapping("/api/admin/entitats/{id}/prestacions")
    @Operation(summary = "Serveis que presta l'entitat")
    public List<PrestacioAdmin> delEntitat(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id)
            throws SQLException {
        return servei.delEntitat(UsuariToken.id(token), id);
    }

    @PostMapping("/api/admin/entitats/{id}/prestacions")
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Afegir un servei que presta l'entitat")
    public PrestacioAdmin crea(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                               @RequestBody PrestacioDades dades) throws SQLException {
        return servei.crea(UsuariToken.id(token), id, dades);
    }

    @PutMapping("/api/admin/prestacions/{id}")
    @Operation(summary = "Canviar els centres on es fa")
    public PrestacioAdmin canviaCentres(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                                        @RequestBody PrestacioDades dades) throws SQLException {
        return servei.canviaCentres(UsuariToken.id(token), id, dades);
    }

    @DeleteMapping("/api/admin/prestacions/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(summary = "Deixar de prestar el servei")
    public void esborra(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id) throws SQLException {
        servei.esborra(UsuariToken.id(token), id);
    }
}
