-- =====================================================================
-- Connectant la Ribera · Usuaris i rols (administració)
-- Taula nova: no modifica cap de les taules de 01-esquema.sql.
--
-- Rols:
--   ADMIN_PLATAFORMA   ho gestiona tot (també els usuaris)
--   ADMIN_AJUNTAMENT   els centres del seu municipi        → municipi_id obligatori
--   ADMIN_ENTITAT      la seua entitat, els seus centres i
--                      els serveis que presta              → entitat_id obligatori
--   BUSCADOR_OCUPACIO  persona que busca feina: compte propi, sense administració
--
-- Docker l'executa sol en una base de dades nova (després de 01-esquema.sql).
-- En una base de dades que ja existix, es pot aplicar sense perdre res:
--   docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/02-usuaris.sql
-- =====================================================================

CREATE TABLE IF NOT EXISTS usuari (
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom               VARCHAR(150) NOT NULL,
    correu            VARCHAR(200) NOT NULL,
    contrasenya_hash  VARCHAR(100) NOT NULL,          -- BCrypt: mai la contrasenya en clar
    rol               VARCHAR(30)  NOT NULL
        CHECK (rol IN ('ADMIN_PLATAFORMA', 'ADMIN_AJUNTAMENT', 'ADMIN_ENTITAT', 'BUSCADOR_OCUPACIO')),
    municipi_id       BIGINT REFERENCES municipi(id),
    entitat_id        BIGINT REFERENCES entitat(id),
    actiu             BOOLEAN     NOT NULL DEFAULT TRUE,
    creat_el          TIMESTAMPTZ NOT NULL DEFAULT now(),
    -- l'admin d'ajuntament té municipi i només ell; l'admin d'entitat té entitat i només ell
    CONSTRAINT usuari_municipi_segons_rol CHECK ((rol = 'ADMIN_AJUNTAMENT') = (municipi_id IS NOT NULL)),
    CONSTRAINT usuari_entitat_segons_rol  CHECK ((rol = 'ADMIN_ENTITAT') = (entitat_id IS NOT NULL))
);

-- Un correu només pot tindre un compte (sense distingir majúscules)
CREATE UNIQUE INDEX IF NOT EXISTS usuari_correu_unic ON usuari (lower(correu));
CREATE INDEX IF NOT EXISTS idx_usuari_municipi ON usuari(municipi_id);
CREATE INDEX IF NOT EXISTS idx_usuari_entitat  ON usuari(entitat_id);
