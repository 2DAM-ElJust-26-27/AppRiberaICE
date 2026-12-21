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
import ribera.model.Entitat;
import ribera.model.peticio.Activacio;
import ribera.model.peticio.EntitatDades;
import ribera.servei.AdminEntitatServei;

import java.sql.SQLException;
import java.util.List;

/**
 * Administració: entitats. Plataforma: totes; entitat: només la seua (sense crear ni esborrar).
 * Spring Security comprova el rol (SeguretatConfig) i el servei, l'àmbit.
 */
@RestController
@RequestMapping("/api/admin/entitats")
@Tag(name = "Admin · entitats")
@SecurityRequirement(name = "token")
public class AdminEntitatControlador {

    private final AdminEntitatServei servei;

    public AdminEntitatControlador(AdminEntitatServei servei) {
        this.servei = servei;
    }

    @GetMapping
    @Operation(summary = "Llista (només el que pot gestionar l'usuari)")
    public List<Entitat> llista(@AuthenticationPrincipal Jwt token) throws SQLException {
        return servei.llista(UsuariToken.id(token));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Crear")
    public Entitat crea(@AuthenticationPrincipal Jwt token, @RequestBody EntitatDades dades) throws SQLException {
        return servei.crea(UsuariToken.id(token), dades);
    }

    @PutMapping("/{id}")
    @Operation(summary = "Modificar")
    public Entitat actualitza(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
                         @RequestBody EntitatDades dades) throws SQLException {
        return servei.actualitza(UsuariToken.id(token), id, dades);
    }

    @PutMapping("/{id}/actiu")
    @Operation(summary = "Activar o desactivar", description = "Desactivat: no ix a la consulta pública, però no s'esborra.")
    public Entitat activa(@AuthenticationPrincipal Jwt token, @PathVariable("id") long id,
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
