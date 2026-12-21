package ribera.servei;

import ribera.model.Centre;
import ribera.model.Referencia;
import ribera.model.Rol;
import ribera.model.Usuari;
import ribera.repositori.UsuariRepositori;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.Objects;

/**
 * Què pot tocar cada usuari. El token diu el rol, però el municipi, l'entitat i si el compte
 * està actiu es tornen a llegir de la BD a cada petició: si l'admin de plataforma canvia un
 * usuari, el canvi s'aplica de seguida.
 */
final class Ambit {

    private Ambit() {
    }

    /** L'usuari de la sessió, si existix i està actiu. */
    static Usuari usuari(Connection c, UsuariRepositori usuaris, long usuariId) throws SQLException {
        Usuari u = usuaris.perId(c, usuariId);
        if (u == null || !Boolean.TRUE.equals(u.actiu())) {
            throw new SensePermisException("El compte no existix o està desactivat");
        }
        return u;
    }

    /** L'usuari ha de tindre un d'aquests rols. */
    static void exigix(Usuari u, Rol... rols) {
        if (!Arrays.asList(rols).contains(u.rol())) {
            throw new SensePermisException("El teu rol no permet fer això");
        }
    }

    static long municipi(Usuari u) {
        return u.municipi().id();
    }

    static long entitat(Usuari u) {
        return u.entitat().id();
    }

    /** Un centre és de l'àmbit de l'usuari? */
    static boolean centreVisible(Usuari u, Centre centre) {
        return switch (u.rol()) {
            case ADMIN_PLATAFORMA -> true;
            case ADMIN_AJUNTAMENT -> mateix(centre.municipi(), municipi(u));
            case ADMIN_ENTITAT -> mateix(centre.titular(), entitat(u)) || mateix(centre.gestor(), entitat(u));
            case BUSCADOR_OCUPACIO -> false;
        };
    }

    /** L'admin d'entitat només pot tocar la seua entitat. */
    static void entitatPropia(Usuari u, long entitatId) {
        if (u.rol() == Rol.ADMIN_ENTITAT && entitat(u) != entitatId) {
            throw new SensePermisException("Només pots gestionar la teua entitat");
        }
    }

    private static boolean mateix(Referencia ref, long id) {
        return ref != null && Objects.equals(ref.id(), id);
    }
}
