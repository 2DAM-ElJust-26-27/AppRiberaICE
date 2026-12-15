package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.repositori.CentreRepositori;
import ribera.repositori.FillsRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.FillsRepositori.Pare.CENTRE;

/**
 * Lògica dels centres: valida els paràmetres i junta el que torna cada repositori.
 * No sap res d'HTTP. Demana una connexió al DataSource (el pool de Spring) i la passa
 * als repositoris; el try-with-resources la torna al pool en acabar.
 */
@Service
public class CentreServei {

    private final DataSource dades;
    private final CentreRepositori centres;
    private final FillsRepositori fills;

    public CentreServei(DataSource dades, CentreRepositori centres, FillsRepositori fills) {
        this.dades = dades;
        this.centres = centres;
        this.fills = fills;
    }

    /** Llista filtrada. Si cap centre complix els filtres, torna una llista buida (no és un error). */
    public List<Centre> llista(Filtre filtre) throws SQLException {
        Validacio.filtre(filtre);
        try (Connection connexio = dades.getConnection()) {
            return centres.tots(connexio, filtre);
        }
    }

    /** Fitxa completa: el centre, els seus contactes i horaris i els serveis que s'hi fan. */
    public Centre fitxa(long id) throws SQLException {
        Validacio.id(id);
        try (Connection connexio = dades.getConnection()) {
            Centre centre = centres.perId(connexio, id);
            if (centre == null) {
                throw new NoTrobatException("No existeix cap centre amb l'id " + id);
            }
            return centre.ambDetall(fills.contactes(connexio, CENTRE, id), fills.horaris(connexio, CENTRE, id),
                    centres.serveis(connexio, id));
        }
    }
}
