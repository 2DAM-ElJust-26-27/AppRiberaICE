# Model de dades · Connectant la Ribera

## Diagrama E/R conceptual amb cardinalitats

Les quatre relacions del diagrama inicial ([`diagrama-er.png`](diagrama-er.png)), ara amb
cardinalitats (mínima, màxima) a cada costat:

![E/R conceptual amb cardinalitats](diagrames/er-conceptual.png)

Al costat de cada entitat s'indica quantes d'aquesta es poden relacionar amb **una** de
l'altra. Per exemple, a Titula: (0,1) al costat d'ENTITAT = un centre té zero o una titular.

| Relació | Entre | Cardinalitat | Es llig així |
| --- | --- | --- | --- |
| **Titula** | Entitat – Centre | (0,1) : (0,N) | Un centre té com a molt una entitat titular (pot no constar). Una entitat pot ser titular de cap o molts centres. |
| **Gestiona** | Entitat – Centre | (0,1) : (0,N) | Igual que Titula, per a l'entitat gestora. Titular i gestor poden ser entitats diferents. |
| **Prestació** | Entitat – Servei | (0,N) : (0,N) | Una entitat presta cap o molts serveis; un servei el poden prestar cap o moltes entitats. Un servei pot existir sense prestador conegut. La parella entitat–servei és única. |
| **Oferir en** | Prestació – Centre | (0,N) : (0,N) | Una prestació es fa en cap o molts centres; en un centre es fan cap o moltes prestacions. Sense centre, la ubicació és desconeguda (no vol dir que siga a domicili). |

`Prestació` és una relació agregada (rectangle al diagrama): té identitat pròpia i és ella,
no l'entitat ni el servei soles, la que es relaciona amb el centre.

## Diagrama físic (taules de PostgreSQL)

```mermaid
erDiagram
    COMARCA ||--o{ MUNICIPI : "té"
    MUNICIPI |o--o{ ENTITAT : "ubica"
    MUNICIPI |o--o{ CENTRE : "ubica"
    FORMA_JURIDICA |o--o{ ENTITAT : "classifica"
    TIPUS_CENTRE |o--o{ CENTRE : "classifica"
    ENTITAT |o--o{ CENTRE : "titula (titular_id)"
    ENTITAT |o--o{ CENTRE : "gestiona (gestor_id)"
    SERVEI ||--o{ PRESTACIO : "es presta"
    ENTITAT ||--o{ PRESTACIO : "presta"
    PRESTACIO ||--o{ PRESTACIO_CENTRE : "s'ofereix"
    CENTRE ||--o{ PRESTACIO_CENTRE : "acull"
    SERVEI ||--o{ SERVEI_COLLECTIU : "s'adreça"
    COLLECTIU ||--o{ SERVEI_COLLECTIU : "rep"
    ENTITAT |o--o{ CONTACTE : "té"
    CENTRE |o--o{ CONTACTE : "té"
    SERVEI |o--o{ CONTACTE : "té"
    ENTITAT |o--o{ HORARI : "té"
    CENTRE |o--o{ HORARI : "té"
    PRESTACIO |o--o{ HORARI : "té"
    HORARI ||--o{ FRANJA : "es divideix"
    FONT_IMPORTACIO ||--o{ IDENTITAT_IMPORTACIO : "registra"

    CENTRE {
        bigint id PK
        varchar nom
        bigint tipus_centre_id FK
        bigint titular_id FK
        bigint gestor_id FK
        bigint municipi_id FK
        numeric latitud "null o amb longitud"
        numeric longitud
    }
    SERVEI {
        bigint id PK
        varchar nom
        text descripcio
    }
    ENTITAT {
        bigint id PK
        varchar nom
        bigint forma_juridica_id FK
        bigint municipi_id FK
    }
    PRESTACIO {
        bigint id PK
        bigint servei_id FK "UNIQUE amb entitat_id"
        bigint entitat_id FK
    }
    PRESTACIO_CENTRE {
        bigint prestacio_id PK, FK
        bigint centre_id PK, FK
    }
    SERVEI_COLLECTIU {
        bigint servei_id PK, FK
        bigint collectiu_id PK, FK
    }
    CONTACTE {
        bigint id PK
        varchar tipus
        varchar valor
        bigint entitat_id FK "només un dels tres pares"
        bigint centre_id FK
        bigint servei_id FK
    }
    HORARI {
        bigint id PK
        bigint entitat_id FK "només un dels tres pares"
        bigint centre_id FK
        bigint prestacio_id FK
        text descripcio
    }
    IDENTITAT_IMPORTACIO {
        bigint font_importacio_id PK, FK
        varchar tipus_registre PK
        varchar codi_origen PK
        bigint registre_id
    }
```

Símbols: `||` exactament un · `|o` zero o un · `o{` zero o molts.

## Regles que garanteix la base de dades

- **ID generats** (`GENERATED ALWAYS AS IDENTITY`). Els codis dels fitxers (ENT03, CEN05...)
  es guarden a `identitat_importacio`, no a les taules: així l'importador pot repetir la
  càrrega i actualitzar el mateix registre.
- **Claus compostes** a `prestacio_centre`, `servei_collectiu` i `identitat_importacio`: la
  mateixa parella no es pot repetir.
- **Contacte i horari** pengen d'un sol pare (`CHECK num_nonnulls(...) = 1`). Els contactes
  pertanyen a entitats, centres o serveis; els horaris a entitats, centres o prestacions.
- La procedència documental es conserva a `dades/`, no en una taula `font`.
  `font_importacio` i `identitat_importacio` continuen actives.
- **Punt complet o cap**: latitud i longitud són les dues null o les dues amb valor, i mai (0,0).
