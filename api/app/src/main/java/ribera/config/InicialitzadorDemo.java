package ribera.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import ribera.repositori.Jdbc;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * Dades de prova (DADES_DEMO=true), després dels usuaris de prova:
 *  - un centre «placeholder» a Sueca, de l'entitat de prova, amb punt, contactes i un servei;
 *  - tres vacants: una de l'ajuntament de Sueca, una de l'entitat al centre de prova i una a Cullera.
 * Es crea una sola vegada (si ja existixen, no es toquen). Es poden esborrar des de l'administració.
 */
@Component
@Order(2)
public class InicialitzadorDemo implements ApplicationRunner {

    public static final String CENTRE_PROVA = "Centre de proves (placeholder)";
    private static final Logger registre = LoggerFactory.getLogger(InicialitzadorDemo.class);

    private final DataSource dades;
    private final boolean actiu;

    public InicialitzadorDemo(DataSource dades, @Value("${ribera.dades-demo}") boolean actiu) {
        this.dades = dades;
        this.actiu = actiu;
    }

    @Override
    public void run(ApplicationArguments arguments) {
        if (!actiu) return;
        try (Connection c = dades.getConnection()) {
            c.setAutoCommit(false);
            try {
                creaDades(c);
                c.commit();
            } catch (SQLException | RuntimeException e) {
                c.rollback();
                throw e;
            }
        } catch (SQLException e) {
            registre.error("No s'han pogut crear les dades de prova (falta aplicar bd/03-vacants-i-activacio.sql?)", e);
        }
    }

    private void creaDades(Connection c) throws SQLException {
        Long sueca = id(c, "SELECT id FROM municipi WHERE nom = 'Sueca' ORDER BY id LIMIT 1");
        Long cullera = id(c, "SELECT id FROM municipi WHERE nom = 'Cullera' ORDER BY id LIMIT 1");
        // La mateixa entitat que té l'usuari entitat@ribera.local
        Long entitat = id(c, "SELECT entitat_id FROM usuari WHERE correu = 'entitat@ribera.local'");
        Long ajuntament = id(c, "SELECT id FROM usuari WHERE correu = 'ajuntament@ribera.local'");
        Long usuariEntitat = id(c, "SELECT id FROM usuari WHERE correu = 'entitat@ribera.local'");
        if (sueca == null || entitat == null) {
            registre.warn("Dades de prova: falten Sueca o l'usuari entitat@ribera.local; no es crea res");
            return;
        }

        Long centre = Jdbc.una(c, "SELECT id FROM centre WHERE nom = ?", rs -> rs.getLong(1), CENTRE_PROVA);
        if (centre == null) {
            Long tipus = id(c, "SELECT id FROM tipus_centre ORDER BY id LIMIT 1");
            centre = Jdbc.una(c, """
                    INSERT INTO centre (nom, tipus_centre_id, titular_id, adreca, municipi_id, codi_postal,
                                        latitud, longitud, precisio_punt)
                    VALUES (?, ?, ?, 'Carrer de les Proves, 1', ?, '46410', 39.2049, -0.3069, 'manual')
                    RETURNING id""", rs -> rs.getLong(1), CENTRE_PROVA, tipus, entitat, sueca);
            Jdbc.executa(c, "INSERT INTO contacte (centre_id, tipus, valor, ordre) VALUES (?, 'telèfon', '960000000', 0)", centre);
            Jdbc.executa(c, "INSERT INTO contacte (centre_id, tipus, valor, ordre) VALUES (?, 'correu', 'proves@ribera.local', 1)", centre);
            // Un dels serveis que ja presta l'entitat també es fa al centre de prova
            Long prestacio = id(c, "SELECT id FROM prestacio WHERE entitat_id = " + entitat + " ORDER BY id LIMIT 1");
            if (prestacio != null) {
                Jdbc.executa(c, "INSERT INTO prestacio_centre (prestacio_id, centre_id) VALUES (?, ?) ON CONFLICT DO NOTHING",
                        prestacio, centre);
            }
            registre.info("Creat el centre de prova «{}»", CENTRE_PROVA);
        }

        long vacantsDeProva = Jdbc.una(c, "SELECT count(*) FROM vacant WHERE titol LIKE '%(prova)'", rs -> rs.getLong(1));
        if (vacantsDeProva == 0) {
            vacant(c, "Auxiliar administratiu/va (prova)", "ADMINISTRACIO", sueca, null, null, 1,
                    "ocupacio@sueca.example", "Atenció al públic i tràmits a l'oficina municipal.", ajuntament);
            vacant(c, "Gerocultor/a (prova)", "CURES", sueca, entitat, centre, 2, "960000000",
                    "Atenció a persones majors al centre de prova. Torn de matí.", usuariEntitat);
            if (cullera != null) {
                vacant(c, "Personal de neteja (prova)", "NETEJA", cullera, entitat, null, 1, "proves@ribera.local",
                        "Neteja d'instal·lacions. Mitja jornada.", usuariEntitat);
            }
            registre.info("Creades les vacants de prova");
        }
    }

    private static void vacant(Connection c, String titol, String categoria, long municipi, Long entitat, Long centre,
                               int places, String contacte, String descripcio, Long publicadaPer) throws SQLException {
        Jdbc.executa(c, """
                INSERT INTO vacant (titol, descripcio, categoria_id, municipi_id, entitat_id, centre_id, places,
                                    contacte, data_limit, publicada_per)
                VALUES (?, ?, (SELECT id FROM categoria_ocupacio WHERE codi = ?), ?, ?, ?, ?, ?,
                        current_date + 60, ?)""",
                titol, descripcio, categoria, municipi, entitat, centre, places, contacte, publicadaPer);
    }

    private static Long id(Connection c, String sql) throws SQLException {
        return Jdbc.una(c, sql, rs -> {
            long valor = rs.getLong(1);
            return rs.wasNull() ? null : valor;
        });
    }
}
