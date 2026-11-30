package ribera.servei;

import ribera.model.Entitat;
import ribera.repositori.EntitatRepositori;
import ribera.repositori.FillsRepositori;

import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.FillsRepositori.Pare.ENTITAT;

/** Lògica de les entitats. */
public class EntitatServei {

    private final EntitatRepositori entitats;
    private final FillsRepositori fills;

    public EntitatServei(EntitatRepositori entitats, FillsRepositori fills) {
        this.entitats = entitats;
        this.fills = fills;
    }

    public List<Entitat> llista() throws SQLException {
        return entitats.totes();
    }

    /** Fitxa completa: contactes, horaris, serveis que presta i centres que té o gestiona. */
    public Entitat fitxa(long id) throws SQLException {
        Validacio.id(id);
        Entitat entitat = entitats.perId(id);
        if (entitat == null) {
            throw new NoTrobatException("No existeix cap entitat amb l'id " + id);
        }
        return entitat.ambDetall(fills.contactes(ENTITAT, id), fills.horaris(ENTITAT, id),
                entitats.serveis(id), entitats.centres(id));
    }
}
