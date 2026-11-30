package ribera.servei;

import ribera.model.Centre;
import ribera.model.Filtre;
import ribera.repositori.CentreRepositori;
import ribera.repositori.FillsRepositori;

import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.FillsRepositori.Pare.CENTRE;

/**
 * Lògica dels centres: valida els paràmetres i junta el que torna cada repositori.
 * No sap res d'HTTP ni d'SQL.
 */
public class CentreServei {

    private final CentreRepositori centres;
    private final FillsRepositori fills;

    public CentreServei(CentreRepositori centres, FillsRepositori fills) {
        this.centres = centres;
        this.fills = fills;
    }

    /** Llista filtrada. Si cap centre complix els filtres, torna una llista buida (no és un error). */
    public List<Centre> llista(Filtre filtre) throws SQLException {
        Validacio.filtre(filtre);
        return centres.tots(filtre);
    }

    /** Fitxa completa: el centre, els seus contactes i horaris i els serveis que s'hi fan. */
    public Centre fitxa(long id) throws SQLException {
        Validacio.id(id);
        Centre centre = centres.perId(id);
        if (centre == null) {
            throw new NoTrobatException("No existeix cap centre amb l'id " + id);
        }
        return centre.ambDetall(fills.contactes(CENTRE, id), fills.horaris(CENTRE, id), centres.serveis(id));
    }
}
