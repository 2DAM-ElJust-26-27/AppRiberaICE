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
import ribera.model.Usuari;
import ribera.model.peticio.UsuariDades;
import ribera.servei.UsuariServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Administració: usuaris i rols. Només l'admin de plataforma.
 * Spring Security comprova el rol (SeguretatConfig) i el servei, l'àmbit.
 */
@RestController
@RequestMapping("/api/admin/usuaris")
@Tag(name = "Admin · usuaris")
@SecurityRequirement(name = "token")
public class AdminUsuariControlador {

    private final UsuariServei servei;

    public AdminUsuariControlador(UsuariServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista (només el que pot gestionar l'usuari)")
    public List<Usuari> llista(@AuthenticationPrincipal Jwt token) throws SQLException {
        return servei.llista(UsuariToken.id(token));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Crear")
    public Usuari crea(@AuthenticationPrincipal Jwt token, @RequestBody UsuariDades dades) throws SQLException {
        return servei.crea(UsuariToken.id(token), dades);
    }

    @PutMapping("/{id}")
    @Operation(summary = "Modificar")
    public Usuari actualitza(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                         @RequestBody UsuariDades dades) throws SQLException {
        return servei.actualitza(UsuariToken.id(token), id, dades);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Operation(summary = "Esborrar")
    public void esborra(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id) throws SQLException {
        servei.esborra(UsuariToken.id(token), id);
    }
}
