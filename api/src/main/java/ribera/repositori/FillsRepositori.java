package ribera.repositori;

import ribera.model.Contacte;
import ribera.model.Horari;

import java.sql.SQLException;
import java.util.List;

/** Contactes: entitat, centre o servei. Horaris: entitat, centre o prestació. */
public class FillsRepositori {

    /** De qui pengen. La columna la posem nosaltres (mai l'usuari), per això es pot concatenar a l'SQL. */
    public enum Pare {
        ENTITAT("entitat_id"), CENTRE("centre_id"), SERVEI("servei_id"), PRESTACIO("prestacio_id");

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
        if (pare == Pare.PRESTACIO) throw new IllegalArgumentException("Contacte sense pare vàlid");
        return bd.llista("SELECT tipus, valor FROM contacte WHERE " + pare.columna + " = ? ORDER BY ordre",
                rs -> new Contacte(rs.getString("tipus"), rs.getString("valor")),
                id);
    }

    public List<Horari> horaris(Pare pare, long id) throws SQLException {
        if (pare == Pare.SERVEI) throw new IllegalArgumentException("Horari sense pare vàlid");
        return bd.llista("SELECT tipus, descripcio FROM horari WHERE " + pare.columna + " = ? ORDER BY ordre",
                rs -> new Horari(rs.getString("tipus"), rs.getString("descripcio")),
                id);
    }

    /** Recupera los horarios de todas las prestaciones del servicio para mantener el contrato REST. */
    public List<Horari> horarisServei(long serveiId) throws SQLException {
        return bd.llista("""
                SELECT h.tipus, h.descripcio FROM horari h
                  JOIN prestacio p ON p.id = h.prestacio_id
                 WHERE p.servei_id = ? ORDER BY h.ordre, h.id""",
                rs -> new Horari(rs.getString("tipus"), rs.getString("descripcio")), serveiId);
    }
}
