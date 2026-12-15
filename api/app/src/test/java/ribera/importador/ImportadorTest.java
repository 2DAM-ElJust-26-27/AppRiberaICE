package ribera.importador;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import ribera.ProvesBd;
import ribera.BaseDadesProves;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static ribera.ProvesBd.compta;

/** Importa les dades i les compara amb manifest.json i comprovacions.json. */
class ImportadorTest {

    private BaseDadesProves bd;

    @BeforeEach
    void prepara() throws Exception {
        bd = ProvesBd.ambDades();
    }

    @Test
    void elsRecomptesQuadrenAmbElManifest() throws Exception {
        assertEquals(19, compta(bd, "entitat"));
        assertEquals(21, compta(bd, "centre"));
        assertEquals(29, compta(bd, "servei"));
        assertEquals(21, compta(bd, "prestacio"));
        assertEquals(11, compta(bd, "prestacio_centre"));
        assertEquals(9, compta(bd, "contacte"));
        assertEquals(19, compta(bd, "horari"));
        assertEquals(47, compta(bd, "municipi"));
        assertEquals(2, compta(bd, "comarca"));
    }

    @Test
    void disseteCentresTenenPunt() throws Exception {
        assertEquals(17L, (long) bd.una("SELECT count(*) FROM centre WHERE latitud IS NOT NULL", rs -> rs.getLong(1)));
    }

    @Test
    void unaSegonaCarregaNoDuplicaRes() throws Exception {
        ProvesBd.importa(bd, ProvesBd.DADES);

        assertEquals(19, compta(bd, "entitat"));
        assertEquals(21, compta(bd, "centre"));
        assertEquals(29, compta(bd, "servei"));
        assertEquals(21, compta(bd, "prestacio"));
        assertEquals(11, compta(bd, "prestacio_centre"));
        assertEquals(9, compta(bd, "contacte"));
        assertEquals(19, compta(bd, "horari"));
        assertEquals(1, compta(bd, "font_importacio"));
    }

    @Test
    void horariosDePrestacionesConservanServicioYEntidad() throws Exception {
        assertEquals(List.of("SER04:ENT01:DIARI", "SER05:ENT02:PUNTUAL PROGRAMADA",
                        "SER13:ENT13:PUNTUAL PROGRAMADA", "SER14:ENT01:VESPRADES/VACANCES",
                        "SER30:ENT01:PUNTUAL PROGRAMADA"),
                ProvesBd.textos(bd, """
                        SELECT codi_origen('servei', p.servei_id) || ':' ||
                               codi_origen('entitat', p.entitat_id) || ':' || h.descripcio
                          FROM horari h JOIN prestacio p ON p.id = h.prestacio_id
                         ORDER BY 1"""));
        assertEquals(0L, (long) bd.una("""
                SELECT count(*) FROM information_schema.tables
                 WHERE table_schema = 'public' AND table_name = 'font'""", rs -> rs.getLong(1)));
    }

    @Test
    void unaSegonaCarregaNoEsborraCorreccions() throws Exception {
        // CEN14 no té adreça al fitxer. La corregim a mà i tornem a importar.
        long cen14 = ProvesBd.idDe(bd, "centre", "CEN14");
        try (Connection c = bd.connecta()) {
            c.createStatement().executeUpdate("UPDATE centre SET adreca = 'Adreça corregida' WHERE id = " + cen14);
        }
        ProvesBd.importa(bd, ProvesBd.DADES);

        assertEquals(List.of("Adreça corregida"),
                ProvesBd.textos(bd, "SELECT adreca FROM centre WHERE id = ?", cen14));
    }

    @Test
    void unCodiErroniDiuOnEsIAturaLaCarrega(@TempDir Path copia) throws Exception {
        bd = ProvesBd.buida();
        // Copiem les dades i fem que una prestació apunte a un centre que no existeix
        for (String fitxer : List.of("catalegs.csv", "territori.csv", "entitats.xml", "centres.json", "serveis.json")) {
            Files.copy(ProvesBd.DADES.resolve(fitxer), copia.resolve(fitxer));
        }
        Path serveis = copia.resolve("serveis.json");
        Files.writeString(serveis, Files.readString(serveis).replace("\"CEN05\"", "\"CEN99\""));

        ErrorImportacio error = assertThrows(ErrorImportacio.class, () -> ProvesBd.importa(bd, copia));
        assertTrue(error.getMessage().contains("serveis.json"), error.getMessage());
        assertTrue(error.getMessage().contains(".prestacions[0].centres[0].centre_codi"), error.getMessage());
        assertTrue(error.getMessage().contains("CEN99"), error.getMessage());

        // Transacció: no s'ha guardat res, ni tan sols els fitxers que anaven bé
        assertEquals(0, compta(bd, "entitat"));
    }

    @Test
    void serveisPrestatsACulleraComAComprovacions() throws Exception {
        assertEquals(List.of("SER12", "SER21", "SER23"), ProvesBd.textos(bd, """
                SELECT DISTINCT codi_origen('servei', p.servei_id)
                  FROM prestacio p
                  JOIN prestacio_centre pc ON pc.prestacio_id = p.id
                  JOIN centre c ON c.id = pc.centre_id
                  JOIN municipi m ON m.id = c.municipi_id
                 WHERE m.nom = 'Cullera'
                 ORDER BY 1"""));
    }
}
