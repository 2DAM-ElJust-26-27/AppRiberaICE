-- =====================================================================
-- Connectant la Ribera · Activar/desactivar registres i vacants d'ocupació
-- Taules noves: no modifica cap taula de 01-esquema.sql ni de 02-usuaris.sql.
--
-- Docker l'executa sol en una base de dades nova (després de 01 i 02).
-- En una base de dades que ja existix, es pot aplicar sense perdre res:
--   docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/03-vacants-i-activacio.sql
-- =====================================================================

-- ---------- Registres desactivats ----------
-- Un centre, servei o entitat desactivat no ix a la consulta pública (mapa, Kevin, fitxes),
-- però no s'esborra: l'administració el pot tornar a activar. Si no hi ha fila, està actiu.
CREATE TABLE IF NOT EXISTS registre_desactivat (
    tipus_registre  VARCHAR(20) NOT NULL CHECK (tipus_registre IN ('centre', 'servei', 'entitat')),
    registre_id     BIGINT      NOT NULL,
    desactivat_el   TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (tipus_registre, registre_id)
);

-- actiu('centre', 5) → true si el centre 5 no està desactivat
CREATE OR REPLACE FUNCTION actiu(p_tipus TEXT, p_id BIGINT) RETURNS BOOLEAN
LANGUAGE sql STABLE AS $$
    SELECT NOT EXISTS (SELECT 1 FROM registre_desactivat
                        WHERE tipus_registre = p_tipus AND registre_id = p_id)
$$;

-- ---------- Vacants d'ocupació ----------

-- Llista tancada de llocs de treball (Kevin les ofereix com a opcions)
CREATE TABLE IF NOT EXISTS categoria_ocupacio (
    id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codi  VARCHAR(30)  NOT NULL UNIQUE,
    nom   VARCHAR(120) NOT NULL
);

INSERT INTO categoria_ocupacio (codi, nom) VALUES
    ('CURES',          'Atenció sociosanitària i cures'),
    ('EDUCACIO',       'Educació i integració social'),
    ('NETEJA',         'Neteja i manteniment'),
    ('HOSTALERIA',     'Hostaleria i cuina'),
    ('COMERC',         'Comerç i atenció al públic'),
    ('ADMINISTRACIO',  'Administració i oficina'),
    ('AGRICULTURA',    'Agricultura i jardineria'),
    ('LOGISTICA',      'Logística, magatzem i transport'),
    ('INDUSTRIA',      'Indústria i producció'),
    ('CONSTRUCCIO',    'Construcció i oficis'),
    ('ALTRES',         'Altres')
ON CONFLICT (codi) DO NOTHING;

-- Una vacant la publica un ajuntament (sense entitat, al seu municipi) o una entitat
-- (amb entitat; opcionalment en un dels seus centres).
CREATE TABLE IF NOT EXISTS vacant (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titol          VARCHAR(200) NOT NULL,
    descripcio     TEXT,
    categoria_id   BIGINT NOT NULL REFERENCES categoria_ocupacio(id),
    municipi_id    BIGINT NOT NULL REFERENCES municipi(id),
    entitat_id     BIGINT REFERENCES entitat(id) ON DELETE CASCADE,
    centre_id      BIGINT REFERENCES centre(id)  ON DELETE SET NULL,
    places         INTEGER CHECK (places IS NULL OR places > 0),
    contacte       VARCHAR(250),          -- correu o telèfon per a apuntar-se
    data_limit     DATE,                  -- després d'aquesta data ja no ix a Kevin
    actiu          BOOLEAN NOT NULL DEFAULT TRUE,
    publicada_per  BIGINT REFERENCES usuari(id) ON DELETE SET NULL,
    publicada_el   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_vacant_municipi  ON vacant(municipi_id);
CREATE INDEX IF NOT EXISTS idx_vacant_categoria ON vacant(categoria_id);
CREATE INDEX IF NOT EXISTS idx_vacant_entitat   ON vacant(entitat_id);
