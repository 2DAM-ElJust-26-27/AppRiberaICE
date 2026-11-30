package ribera.repositori;

import ribera.model.Contacte;
import ribera.model.Horari;

import java.sql.SQLException;
import java.util.List;

/** Contactes i horaris, que poden penjar d'una entitat, d'un centre o d'un servei. */
public class FillsRepositori {

    /** De qui pengen. La columna la posem nosaltres (mai l'usuari), per això es pot concatenar a l'SQL. */
    public enum Pare {
        ENTITAT("entitat_id"), CENTRE("centre_id"), SERVEI("servei_id");

        final String columna;

        Pare(String columna) {
            this.columna = columna;
        }

        public String columna() {
            return columna;
        }
    }

    private final BaseDades bd;

    public FillsRepositori(BaseDades bd) {
        this.bd = bd;
    }

    public List<Contacte> contactes(Pare pare, long id) throws SQLException {
        return bd.llista("SELECT tipus, valor FROM contacte WHERE " + pare.columna + " = ? ORDER BY ordre",
                rs -> new Contacte(rs.getString("tipus"), rs.getString("valor")),
                id);
    }

    public List<Horari> horaris(Pare pare, long id) throws SQLException {
        return bd.llista("SELECT tipus, descripcio FROM horari WHERE " + pare.columna + " = ? ORDER BY ordre",
                rs -> new Horari(rs.getString("tipus"), rs.getString("descripcio")),
                id);
    }
}
