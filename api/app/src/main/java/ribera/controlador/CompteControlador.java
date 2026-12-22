package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Sessio;
import ribera.model.Usuari;
import ribera.model.peticio.CanviContrasenya;
import ribera.model.peticio.Credencials;
import ribera.model.peticio.Registre;
import ribera.servei.CompteServei;

import java.sql.SQLException;

/**
 *   POST /api/auth/login         correu i contrasenya → token
 *   POST /api/auth/registre      compte nou de buscador d'ocupació → token
 *   GET  /api/auth/jo            qui soc (amb token)
 *   PUT  /api/auth/contrasenya   canviar la contrasenya (amb token)
 */
@RestController
@RequestMapping("/api/auth")
@Tag(name = "Compte", description = "Inici de sessió i compte propi")
public class CompteControlador {

    private final CompteServei servei;

    public CompteControlador(CompteServei servei) {
        this.servei = servei;
    }

    @PostMapping("/login")
    @Operation(summary = "Iniciar sessió", description = "Torna el token per a la capçalera Authorization: Bearer. "
            + "Després de 5 intents incorrectes respon 429 durant 5 minuts.")
    public Sessio login(@RequestBody Credencials credencials, HttpServletRequest peticio) throws SQLException {
        return servei.login(credencials, peticio.getRemoteAddr());
    }

    @PostMapping("/registre")
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Registrar-se com a buscador d'ocupació")
    public Sessio registre(@RequestBody Registre registre) throws SQLException {
        return servei.registre(registre);
    }

    @GetMapping("/jo")
    @SecurityRequirement(name = "token")
    @Operation(summary = "Usuari de la sessió")
    public Usuari jo(@AuthenticationPrincipal Jwt token) throws SQLException {
        return servei.jo(UsuariToken.id(token));
    }

    @PutMapping("/contrasenya")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @SecurityRequirement(name = "token")
    @Operation(summary = "Canviar la contrasenya pròpia")
    public void contrasenya(@AuthenticationPrincipal Jwt token, @RequestBody CanviContrasenya canvi)
            throws SQLException {
        servei.canviaContrasenya(UsuariToken.id(token), canvi);
    }
}
