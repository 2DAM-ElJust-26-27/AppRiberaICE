package ribera.repositori;

import ribera.model.Cataleg;
import ribera.model.Centre;
import ribera.model.Contacte;
import ribera.model.Entitat;
import ribera.model.Horari;
import ribera.model.Servei;
import ribera.repositori.FillsRepositori.Pare;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * Tot l'SQL de l'importador. Rep una connexió ja oberta perquè tota la càrrega va en una
 * sola transacció (la controla l'Importador).
 *
 * Política per poder repetir la càrrega:
 *  - Cada registre amb codi es busca a identitat_importacio. Si ja hi és, s'ACTUALITZA el
 *    mateix id; si no, s'INSEREIX i es registra el codi. Mai es duplica.
 *  - En actualitzar, un null del fitxer no esborra una dada que ja tenim (COALESCE):
 *    així no perdem correccions fetes a la base de dades.
 *  - Relacions (servei–col·lectiu, prestació, prestació–centre) i fills (contactes, horaris)
 *    només s'afegixen si encara no existixen.
 */
public class ImportacioRepositori {

    private static final List<String> CATALEGS = List.of("forma_juridica", "tipus_centre", "collectiu");

    private final Connection c;
    private long paquetId;

    public ImportacioRepositori(Connection c) {
        this.c = c;
    }

    // ------------------------------------------------------------------ paquet i identitats

    /** Crea o actualitza el paquet d'importació (ribera-sprint1) i el recorda per a la resta de mètodes. */
    public void paquet(String nom, int versio) throws SQLException {
        paquetId = id("""
                INSERT INTO font_importacio (nom, versio, data_darrera_carrega) VALUES (?, ?, now())
                ON CONFLICT (nom) DO UPDATE SET versio = EXCLUDED.versio, data_darrera_carrega = now()
                RETURNING id""", nom, versio);
    }

    /** Versió del paquet que hi ha carregada, o -1 si encara no s'ha carregat mai. */
    public int versioCarregada(String nom) throws SQLException {
        try (PreparedStatement ps = prepara("SELECT versio FROM font_importacio WHERE nom = ?", nom);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : -1;
        }
    }

    /** Id que va rebre un codi en una càrrega anterior, o null si és nou. */
    public Long idDelCodi(String tipus, String codi) throws SQLException {
        try (PreparedStatement ps = prepara("""
                SELECT registre_id FROM identitat_importacio
                 WHERE font_importacio_id = ? AND tipus_registre = ? AND codi_origen = ?""",
                paquetId, tipus, codi);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : null;
        }
    }

    public void registraCodi(String tipus, String codi, long id) throws SQLException {
        executa("""
                INSERT INTO identitat_importacio (font_importacio_id, tipus_registre, codi_origen, registre_id)
                VALUES (?, ?, ?, ?)""", paquetId, tipus, codi, id);
    }

    // ------------------------------------------------------------------ catàlegs i territori

    /** Els catàlegs ja tenen el codi com a columna única: insert o update en una sola sentència. */
    public long cataleg(Cataleg cat) throws SQLException {
        if (!CATALEGS.contains(cat.taula())) {
            throw new IllegalArgumentException("Catàleg desconegut: " + cat.taula());
        }
        // El nom de la taula ve de la llista de dalt, no del fitxer: es pot concatenar
        return id("INSERT INTO " + cat.taula() + " (codi, nom) VALUES (?, ?) "
                + "ON CONFLICT (codi) DO UPDATE SET nom = EXCLUDED.nom RETURNING id", cat.codi(), cat.nom());
    }

    public long insereixComarca(String nom) throws SQLException {
        return id("INSERT INTO comarca (nom) VALUES (?) RETURNING id", nom);
    }

    public void actualitzaComarca(long id, String nom) throws SQLException {
        executa("UPDATE comarca SET nom = ? WHERE id = ?", nom, id);
    }

    public long insereixMunicipi(String nom, long comarcaId) throws SQLException {
        return id("INSERT INTO municipi (nom, comarca_id) VALUES (?, ?) RETURNING id", nom, comarcaId);
    }

    public void actualitzaMunicipi(long id, String nom, long comarcaId) throws SQLException {
        executa("UPDATE municipi SET nom = ?, comarca_id = ? WHERE id = ?", nom, comarcaId, id);
    }

    // ------------------------------------------------------------------ entitats, centres i serveis
    // Els ids de les referències (municipiId, titularId...) ja els ha resolt l'Importador.

    public long insereixEntitat(Entitat e, Long formaId, Long municipiId) throws SQLException {
        return id("""
                INSERT INTO entitat (nom, forma_juridica_id, sector, adreca, municipi_id, codi_postal)
                VALUES (?, ?, ?, ?, ?, ?) RETURNING id""",
                e.nom(), formaId, e.sector(), e.adreca(), municipiId, e.codiPostal());
    }

    public void actualitzaEntitat(long id, Entitat e, Long formaId, Long municipiId) throws SQLException {
        executa("""
                UPDATE entitat SET nom = ?,
                       forma_juridica_id = COALESCE(?, forma_juridica_id),
                       sector = COALESCE(?, sector),
                       adreca = COALESCE(?, adreca),
                       municipi_id = COALESCE(?, municipi_id),
                       codi_postal = COALESCE(?, codi_postal)
                 WHERE id = ?""",
                e.nom(), formaId, e.sector(), e.adreca(), municipiId, e.codiPostal(), id);
    }

    public long insereixCentre(Centre ce, Long tipusId, Long titularId, Long gestorId, Long municipiId)
            throws SQLException {
        return id("""
                INSERT INTO centre (nom, tipus_centre_id, titular_id, gestor_id, adreca, municipi_id,
                                    codi_postal, latitud, longitud, precisio_punt)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id""",
                ce.nom(), tipusId, titularId, gestorId, ce.adreca(), municipiId,
                ce.codiPostal(), ce.latitud(), ce.longitud(), ce.precisioPunt());
    }

    /** El punt només es canvia si el fitxer en porta un (latitud i longitud van sempre juntes). */
    public void actualitzaCentre(long id, Centre ce, Long tipusId, Long titularId, Long gestorId, Long municipiId)
            throws SQLException {
        executa("""
                UPDATE centre SET nom = ?,
                       tipus_centre_id = COALESCE(?, tipus_centre_id),
                       titular_id = COALESCE(?, titular_id),
                       gestor_id = COALESCE(?, gestor_id),
                       adreca = COALESCE(?, adreca),
                       municipi_id = COALESCE(?, municipi_id),
                       codi_postal = COALESCE(?, codi_postal),
                       latitud = COALESCE(?, latitud),
                       longitud = COALESCE(?, longitud),
                       precisio_punt = COALESCE(?, precisio_punt)
                 WHERE id = ?""",
                ce.nom(), tipusId, titularId, gestorId, ce.adreca(), municipiId, ce.codiPostal(),
                ce.latitud(), ce.longitud(), ce.precisioPunt(), id);
    }

    /** Punts dels complements: només s'omplin centres que encara no en tenen (no es sobreescriu CEN05). */
    public void puntSiNoEnTe(long centreId, Double latitud, Double longitud, String precisio) throws SQLException {
        executa("UPDATE centre SET latitud = ?, longitud = ?, precisio_punt = ? WHERE id = ? AND latitud IS NULL",
                latitud, longitud, precisio, centreId);
    }

    public long insereixServei(Servei s) throws SQLException {
        return id("""
                INSERT INTO servei (nom, descripcio, modalitat_codi, via_acces, cobertura, observacions)
                VALUES (?, ?, ?, ?, ?, ?) RETURNING id""",
                s.nom(), s.descripcio(), s.modalitat(), s.viaAcces(), s.cobertura(), s.observacions());
    }

    public void actualitzaServei(long id, Servei s) throws SQLException {
        executa("""
                UPDATE servei SET nom = ?,
                       descripcio = COALESCE(?, descripcio),
                       modalitat_codi = COALESCE(?, modalitat_codi),
                       via_acces = COALESCE(?, via_acces),
                       cobertura = COALESCE(?, cobertura),
                       observacions = COALESCE(?, observacions)
                 WHERE id = ?""",
                s.nom(), s.descripcio(), s.modalitat(), s.viaAcces(), s.cobertura(), s.observacions(), id);
    }

    // ------------------------------------------------------------------ relacions

    public void serveiCollectiu(long serveiId, long collectiuId) throws SQLException {
        executa("INSERT INTO servei_collectiu (servei_id, collectiu_id) VALUES (?, ?) ON CONFLICT DO NOTHING",
                serveiId, collectiuId);
    }

    /** La prestació s'identifica per la parella servei–entitat (única a la taula). */
    public long prestacio(long serveiId, long entitatId) throws SQLException {
        executa("INSERT INTO prestacio (servei_id, entitat_id) VALUES (?, ?) ON CONFLICT DO NOTHING",
                serveiId, entitatId);
        return id("SELECT id FROM prestacio WHERE servei_id = ? AND entitat_id = ?", serveiId, entitatId);
    }

    public void prestacioCentre(long prestacioId, long centreId) throws SQLException {
        executa("INSERT INTO prestacio_centre (prestacio_id, centre_id) VALUES (?, ?) ON CONFLICT DO NOTHING",
                prestacioId, centreId);
    }

    // ------------------------------------------------------------------ fills: contactes i horaris

    /** Afig el contacte si el pare encara no en té un d'igual (mateix tipus i valor). */
    public void contacte(Pare pare, long id, Contacte ct, int ordre) throws SQLException {
        if (pare == Pare.PRESTACIO) throw new IllegalArgumentException("Contacte sense pare vàlid");
        String col = pare.columna();
        executa("INSERT INTO contacte (" + col + ", tipus, valor, ordre) SELECT ?::bigint, ?, ?, ?::int "
                + "WHERE NOT EXISTS (SELECT 1 FROM contacte WHERE " + col + " = ? AND tipus = ? AND valor = ?)",
                id, ct.tipus(), ct.valor(), ordre, id, ct.tipus(), ct.valor());
    }

    /** Afig l'horari si el pare encara no en té un d'igual. */
    public void horari(Pare pare, long id, Horari h, int ordre) throws SQLException {
        if (pare == Pare.SERVEI) throw new IllegalArgumentException("Horari sense pare vàlid");
        String col = pare.columna();
        executa("INSERT INTO horari (" + col + ", tipus, descripcio, ordre) SELECT ?::bigint, ?, ?, ?::int "
                + "WHERE NOT EXISTS (SELECT 1 FROM horari WHERE " + col + " = ? "
                + "AND tipus IS NOT DISTINCT FROM ? AND descripcio IS NOT DISTINCT FROM ?)",
                id, h.tipus(), h.descripcio(), ordre, id, h.tipus(), h.descripcio());
    }

    // ------------------------------------------------------------------ resum

    /** Files d'una taula (per al missatge final). La taula la posem nosaltres. */
    public long compta(String taula) throws SQLException {
        return id("SELECT count(*) FROM " + taula);
    }

    // ------------------------------------------------------------------ JDBC

    /** Executa una sentència que torna un sol número (RETURNING id o count). */
    private long id(String sql, Object... valors) throws SQLException {
        try (PreparedStatement ps = prepara(sql, valors); ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getLong(1);
        }
    }

    private void executa(String sql, Object... valors) throws SQLException {
        try (PreparedStatement ps = prepara(sql, valors)) {
            ps.executeUpdate();
        }
    }

    private PreparedStatement prepara(String sql, Object... valors) throws SQLException {
        PreparedStatement ps = c.prepareStatement(sql);
        for (int i = 0; i < valors.length; i++) {
            ps.setObject(i + 1, valors[i]);
        }
        return ps;
    }
}
