package ribera.controlador;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import ribera.model.Usuari;
import ribera.servei.UsuariServei;

import java.security.Principal;

/** GET /api/sessio: comprova l'usuari i la contrasenya i diu quin rol i àmbit té. */
@RestController
@Tag(name = "Sessió", description = "Inici de sessió de l'administració")
public class SessioControlador {

    private final UsuariServei servei;

    public SessioControlador(UsuariServei servei) {
        this.servei = servei;
    }

    @GetMapping("/api/sessio")
    @Operation(summary = "Usuari que ha iniciat sessió",
            description = "Cal enviar usuari i contrasenya (HTTP Basic). 200 amb el rol i l'àmbit, o 401 si no són correctes.")
    public Usuari sessio(Principal principal) {
        return servei.perNom(principal.getName());
    }
}