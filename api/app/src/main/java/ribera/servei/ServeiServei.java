package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Filtre;
import ribera.model.Referencia;
import ribera.model.Servei;
import ribera.repositori.FillsRepositori;
import ribera.repositori.ServeiRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static ribera.repositori.FillsRepositori.Pare.SERVEI;

/**
 * Lògica dels serveis socials (el nom és «servei del Servei»: la capa servei
 * de l'entitat Servei).
 */
@Service
public class ServeiServei {

    private final DataSource dades;
    private final ServeiRepositori serveis;
    private final FillsRepositori fills;

    public ServeiServei(DataSource dades, ServeiRepositori serveis, FillsRepositori fills) {
        this.dades = dades;
        this.serveis = serveis;
        this.fills = fills;
    }

    /**
     * Llista filtrada al servidor. A cada servei li afegim per a qui és, on es fa i en quin
     * tipus de lloc: així l'assistent de l'app pot preparar la pregunta següent.
     */
    public List<Servei> llista(Filtre filtre) throws SQLException {
        Validacio.filtre(filtre);
        try (Connection connexio = dades.getConnection()) {
            List<Servei> trobats = serveis.tots(connexio, filtre);

            // Tres consultes per a tots els serveis (no tres per cada servei)
            Map<Long, List<Referencia>> collectius = serveis.collectiusPerServei(connexio);
            Map<Long, List<Referencia>> municipis = serveis.municipisPerServei(connexio);
            Map<Long, List<Referencia>> tipus = serveis.tipusCentrePerServei(connexio);

            List<Servei> resultat = new ArrayList<>();
            for (Servei s : trobats) {
                resultat.add(s.ambUbicacions(
                        collectius.getOrDefault(s.id(), List.of()),
                        municipis.getOrDefault(s.id(), List.of()),
                        tipus.getOrDefault(s.id(), List.of())));
            }
            return resultat;
        }
    }

    /** Fitxa completa: per a qui és, contactes, horaris i qui el presta i on. */
    public Servei fitxa(long id) throws SQLException {
        Validacio.id(id);
        try (Connection connexio = dades.getConnection()) {
            Servei servei = serveis.perId(connexio, id);
            if (servei == null) {
                throw new NoTrobatException("No existeix cap servei amb l'id " + id);
            }
            // La ficha reúne los horarios de las prestaciones sin cambiar el JSON que recibe Flutter.
            return servei.ambDetall(serveis.collectius(connexio, id), fills.contactes(connexio, SERVEI, id),
                    fills.horarisServei(connexio, id), serveis.prestacions(connexio, id));
        }
    }
}
