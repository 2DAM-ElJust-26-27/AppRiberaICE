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
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Servei;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.ServeiDades;
import ribera.servei.AdminServeiServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Administració: catàleg de serveis, també els desactivats. Només l'admin de plataforma.
 * Spring Security comprova el rol (SeguretatConfig) i el servei, l'àmbit.
 */
@RestController
@RequestMapping("/api/admin/serveis")
@Tag(name = "Admin · serveis")
@SecurityRequirement(name = "token")
public class AdminServeiControlador {

    private final AdminServeiServei servei;

    public AdminServeiControlador(AdminServeiServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista, també els desactivats")
    public List<Servei> llista(@AuthenticationPrincipal Jwt token) throws SQLException {
        return servei.llista(UsuariToken.id(token));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Fitxa per a editar (també si està desactivat)")
    public Servei fitxa(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id) throws SQLException {
        return servei.fitxa(UsuariToken.id(token), id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Crear")
    public Servei crea(@AuthenticationPrincipal Jwt token, @RequestBody ServeiDades dades) throws SQLException {
        return servei.crea(UsuariToken.id(token), dades);
    }

    @PutMapping("/{id}")
    @Operation(summary = "Modificar")
    public Servei actualitza(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                         @RequestBody ServeiDades dades) throws SQLException {
        return servei.actualitza(UsuariToken.id(token), id, dades);
    }

    @PutMapping("/{id}/actiu")
    @Operation(summary = "Activar o desactivar", description = "Desactivat: no ix a la consulta pública, però no s'esborra.")
    public Servei activa(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                       @RequestBody Activacio activacio) throws SQLException {
        return servei.activa(UsuariToken.id(token), id, activacio);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(summary = "Esborrar")
    public void esborra(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id) throws SQLException {
        servei.esborra(UsuariToken.id(token), id);
    }
}
