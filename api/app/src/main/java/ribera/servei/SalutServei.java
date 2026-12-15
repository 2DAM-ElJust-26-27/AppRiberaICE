package ribera.servei;

import org.springframework.stereotype.Service;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/** Comprova que l'API pot parlar amb PostgreSQL (la fa servir GET /api/salut). */
@Service
public class SalutServei {

    private final DataSource dades;

    public SalutServei(DataSource dades) {
        this.dades = dades;
    }

    /** Fa una consulta mínima. Si la BD no respon, llança SQLException i la resposta serà un 503. */
    public void comprova() throws SQLException {
        try (Connection connexio = dades.getConnection();
             Statement sentencia = connexio.createStatement();
             ResultSet rs = sentencia.executeQuery("SELECT 1")) {
            rs.next();
        }
    }
}
