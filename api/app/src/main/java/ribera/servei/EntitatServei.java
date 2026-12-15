package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Entitat;
import ribera.repositori.EntitatRepositori;
import ribera.repositori.FillsRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import static ribera.repositori.FillsRepositori.Pare.ENTITAT;

/** Lògica de les entitats. */
@Service
public class EntitatServei {

    private final DataSource dades;
    private final EntitatRepositori entitats;
    private final FillsRepositori fills;

    public EntitatServei(DataSource dades, EntitatRepositori entitats, FillsRepositori fills) {
        this.dades = dades;
        this.entitats = entitats;
        this.fills = fills;
    }

    public List<Entitat> llista() throws SQLException {
        try (Connection connexio = dades.getConnection()) {
            return entitats.totes(connexio);
        }
    }

    /** Fitxa completa: contactes, horaris, serveis que presta i centres que té o gestiona. */
    public Entitat fitxa(long id) throws SQLException {
        Validacio.id(id);
        try (Connection connexio = dades.getConnection()) {
            Entitat entitat = entitats.perId(connexio, id);
            if (entitat == null) {
                throw new NoTrobatException("No existeix cap entitat amb l'id " + id);
            }
            return entitat.ambDetall(fills.contactes(connexio, ENTITAT, id), fills.horaris(connexio, ENTITAT, id),
                    entitats.serveis(connexio, id), entitats.centres(connexio, id));
        }
    }
}
