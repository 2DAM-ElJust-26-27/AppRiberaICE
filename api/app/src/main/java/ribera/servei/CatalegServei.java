package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Catalegs;
import ribera.repositori.CatalegRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/** Llistes dels desplegables (municipis, tipus de centre, formes jurídiques i col·lectius). */
@Service
public class CatalegServei {

    private final DataSource dades;
    private final CatalegRepositori catalegs;

    public CatalegServei(DataSource dades, CatalegRepositori catalegs) {
        this.dades = dades;
        this.catalegs = catalegs;
    }

    public Catalegs tots() throws SQLException {
        try (Connection c = dades.getConnection()) {
            return new Catalegs(catalegs.municipis(c), catalegs.tipusCentre(c),
                    catalegs.formesJuridiques(c), catalegs.collectius(c), catalegs.categoriesOcupacio(c));
        }
    }
}
