package ribera.servei;

import org.springframework.stereotype.Service;
import ribera.model.Rol;
import ribera.model.Vacant;
import ribera.repositori.UsuariRepositori;
import ribera.repositori.VacantRepositori;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

/** Vacants per a Kevin: només buscadors d'ocupació amb sessió; actives i no caducades. */
@Service
public class VacantServei {

    private final DataSource dades;
    private final VacantRepositori vacants;
    private final UsuariRepositori usuaris;

    public VacantServei(DataSource dades, VacantRepositori vacants, UsuariRepositori usuaris) {
        this.dades = dades;
        this.vacants = vacants;
        this.usuaris = usuaris;
    }

    public List<Vacant> llista(long usuariId, Long municipiId, Long categoriaId) throws SQLException {
        Validacio.idOpcional(municipiId);
        Validacio.idOpcional(categoriaId);
        try (Connection c = dades.getConnection()) {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.BUSCADOR_OCUPACIO);
            return vacants.visibles(c, municipiId, categoriaId);
        }
    }

    public Vacant fitxa(long usuariId, long id) throws SQLException {
        Validacio.id(id);
        try (Connection c = dades.getConnection()) {
            Ambit.exigix(Ambit.usuari(c, usuaris, usuariId), Rol.BUSCADOR_OCUPACIO);
            Vacant v = vacants.visible(c, id);
            if (v == null) throw new NoTrobatException("No existix cap vacant oberta amb l'id " + id);
            return v;
        }
    }
}
