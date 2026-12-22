package ribera.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import ribera.model.Rol;
import ribera.repositori.CatalegRepositori;
import ribera.repositori.Jdbc;
import ribera.repositori.UsuariRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * En arrancar l'API:
 *  1. Si no hi ha cap usuari, crea l'admin de plataforma amb ADMIN_CORREU i ADMIN_CONTRASENYA.
 *     Des d'ell es creen els altres usuaris a la pantalla «Usuaris».
 *  2. Si USUARIS_DEMO=true, crea (si no existixen) un usuari de cada rol per a provar l'app.
 *     Amb una contrasenya que està escrita al repositori no els crea: qualsevol podria entrar.
 */
@Component
@Order(1)
public class InicialitzadorUsuaris implements ApplicationRunner {

    private static final Logger registre = LoggerFactory.getLogger(InicialitzadorUsuaris.class);
    private static final String TAULA_NO_EXISTIX = "42P01";

    private final DataSource dades;
    private final UsuariRepositori usuaris;
    private final CatalegRepositori catalegs;
    private final PasswordEncoder xifrador;
    private final String adminCorreu;
    private final String adminContrasenya;
    private final boolean demo;
    private final String demoContrasenya;

    public InicialitzadorUsuaris(DataSource dades, UsuariRepositori usuaris, CatalegRepositori catalegs,
                                 PasswordEncoder xifrador,
                                 @Value("${ribera.admin.correu}") String adminCorreu,
                                 @Value("${ribera.admin.contrasenya}") String adminContrasenya,
                                 @Value("${ribera.usuaris-demo.actius}") boolean demo,
                                 @Value("${ribera.usuaris-demo.contrasenya}") String demoContrasenya) {
        this.dades = dades;
        this.usuaris = usuaris;
        this.catalegs = catalegs;
        this.xifrador = xifrador;
        this.adminCorreu = adminCorreu;
        this.adminContrasenya = adminContrasenya;
        this.demo = demo;
        this.demoContrasenya = demoContrasenya;
    }

    @Override
    public void run(ApplicationArguments arguments) {
        try (Connection c = dades.getConnection()) {
            if (usuaris.compta(c) == 0 && !adminCorreu.isBlank() && !adminContrasenya.isBlank()) {
                crea(c, "Administració de la plataforma", adminCorreu, adminContrasenya, Rol.ADMIN_PLATAFORMA, null, null);
                registre.info("Creat l'admin de plataforma {}", adminCorreu);
                if (ValorsPublics.esContrasenya(adminContrasenya)) {
                    registre.warn("ADMIN_CONTRASENYA té el valor públic del repositori: "
                            + "canvieu la contrasenya de {} des de l'app ara mateix", adminCorreu);
                }
            }
            if (demo && !demoContrasenya.isBlank()) {
                if (ValorsPublics.esContrasenya(demoContrasenya)) {
                    registre.warn("USUARIS_DEMO_CONTRASENYA té el valor públic del repositori: "
                            + "no es creen els usuaris de prova. Poseu-ne una de pròpia.");
                } else {
                    creaDemo(c);
                }
            }
        } catch (SQLException e) {
            if (TAULA_NO_EXISTIX.equals(e.getSQLState())) {
                // Base de dades creada abans que existira la taula: l'API pública funciona igual
                registre.error("Falta la taula usuari. Apliqueu bd/02-usuaris.sql (vegeu docs/ADMINISTRACIO.md)");
            } else {
                registre.error("No s'han pogut crear els usuaris inicials", e);
            }
        }
    }

    private void creaDemo(Connection c) throws SQLException {
        Long sueca = catalegs.municipiPerNom(c, "Sueca");
        // L'entitat titular de més centres: així l'admin d'entitat de prova té coses a gestionar
        Long entitat = Jdbc.una(c, """
                SELECT titular_id FROM centre WHERE titular_id IS NOT NULL
                 GROUP BY titular_id ORDER BY count(*) DESC, titular_id LIMIT 1""", rs -> rs.getLong(1));
        if (sueca != null) {
            crea(c, "Ajuntament de Sueca (prova)", "ajuntament@ribera.local", demoContrasenya,
                    Rol.ADMIN_AJUNTAMENT, sueca, null);
        }
        if (entitat != null) {
            crea(c, "Entitat (prova)", "entitat@ribera.local", demoContrasenya, Rol.ADMIN_ENTITAT, null, entitat);
        }
        crea(c, "Persona que busca feina (prova)", "persona@ribera.local", demoContrasenya,
                Rol.BUSCADOR_OCUPACIO, null, null);
    }

    private void crea(Connection c, String nom, String correu, String contrasenya, Rol rol,
                      Long municipi, Long entitat) throws SQLException {
        if (usuaris.perCorreu(c, correu) == null) {
            usuaris.insereix(c, nom, correu, xifrador.encode(contrasenya), rol, municipi, entitat, true);
        }
    }
}
