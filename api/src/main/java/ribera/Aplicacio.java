package ribera;

import com.fasterxml.jackson.annotation.JsonInclude;
import io.javalin.Javalin;
import io.javalin.json.JavalinJackson;
import ribera.controlador.CentreControlador;
import ribera.controlador.EntitatControlador;
import ribera.controlador.GestorErrors;
import ribera.controlador.ServeiControlador;
import ribera.repositori.BaseDades;
import ribera.repositori.CentreRepositori;
import ribera.repositori.EntitatRepositori;
import ribera.repositori.FillsRepositori;
import ribera.repositori.ServeiRepositori;
import ribera.servei.CentreServei;
import ribera.servei.EntitatServei;
import ribera.servei.ServeiServei;

import java.sql.Connection;

/**
 * Punt d'entrada de l'API. Ací només es munten les capes i s'arranca el servidor:
 *
 *   controlador (HTTP) → servei (lògica) → repositori (SQL) → entitats (model)
 *
 * Les dades les carrega abans l'importador (ribera.importador.Importador), que és un altre programa.
 */
public class Aplicacio {

    public static void main(String[] args) throws Exception {
        BaseDades bd = BaseDades.desDeEntorn();
        esperaBaseDades(bd);
        crea(bd).start(8080);
    }

    /** Crea l'aplicació i hi injecta les dependències (separat de main per poder provar-la). */
    public static Javalin crea(BaseDades bd) {
        // Repositoris: parlen amb PostgreSQL
        FillsRepositori fills = new FillsRepositori(bd);
        CentreRepositori centres = new CentreRepositori(bd);
        ServeiRepositori serveis = new ServeiRepositori(bd);
        EntitatRepositori entitats = new EntitatRepositori(bd);

        // Serveis: reben els repositoris pel constructor
        CentreServei centreServei = new CentreServei(centres, fills);
        ServeiServei serveiServei = new ServeiServei(serveis, fills);
        EntitatServei entitatServei = new EntitatServei(entitats, fills);

        Javalin app = Javalin.create(config -> {
            // Els camps null no s'envien (per exemple, les llistes que només té la fitxa)
            config.jsonMapper(new JavalinJackson().updateMapper(mapper ->
                    mapper.setSerializationInclusion(JsonInclude.Include.NON_NULL)));
            // L'app web s'obri en un altre port: el navegador necessita permís (CORS)
            config.bundledPlugins.enableCors(cors -> cors.addRule(regla -> regla.anyHost()));
        });

        // Controladors: reben els serveis pel constructor
        new CentreControlador(centreServei).registra(app);
        new ServeiControlador(serveiServei).registra(app);
        new EntitatControlador(entitatServei).registra(app);
        GestorErrors.registra(app);
        return app;
    }

    /** Docker arranca la BD i l'API alhora: esperem fins que la BD respon. */
    private static void esperaBaseDades(BaseDades bd) throws InterruptedException {
        for (int intent = 1; intent <= 30; intent++) {
            try (Connection c = bd.connecta()) {
                return;
            } catch (Exception e) {
                System.out.println("Esperant la base de dades...");
                Thread.sleep(2000);
            }
        }
        throw new IllegalStateException("No s'ha pogut connectar a la base de dades");
    }
}
