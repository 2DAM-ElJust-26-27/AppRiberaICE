# Administració per rols · Connectant la Ribera

Fins ara l'app només consultava. Ara té **comptes d'usuari** i **pantalles d'administració**.
Cada pantalla està protegida per rol a l'app, i l'API torna a comprovar-ho a cada petició.
La consulta pública (mapa, Kevin i fitxes) continua igual i no necessita iniciar sessió.

Documents relacionats: [contracte de l'API](CONTRACTE.md) · [Spring](SPRING.md) · [guia](GUIA.md).

## Rols

| Rol (codi) | Qui és | Què pot fer |
| --- | --- | --- |
| **Admin plataforma** (`ADMIN_PLATAFORMA`) | qui porta el directori | Tot: centres, entitats, serveis (i els seus col·lectius), quins serveis presta cada entitat, i els **usuaris i els seus rols**. |
| **Admin ajuntament** (`ADMIN_AJUNTAMENT`) | personal d'un ajuntament | Els **centres del seu municipi**: crear (sempre al seu municipi), modificar, activar/desactivar i esborrar. Publica **vacants** al seu municipi. |
| **Admin entitat** (`ADMIN_ENTITAT`) | personal d'una entitat | Les **dades de la seua entitat** (no la pot crear ni esborrar, sí desactivar), els **centres que té o gestiona** (només el titular els pot esborrar), **quins serveis presta i en quins centres**, i les **vacants** de l'entitat. |
| **Buscador d'ocupació** (`BUSCADOR_OCUPACIO`) | persona que busca feina | Es pot **registrar sola**. A **Kevin** pot triar «Vacants» i buscar ofertes per zona i lloc de treball. **No** veu cap pantalla d'administració. |

**Iniciar sessió és opcional.** El mapa, Kevin (serveis), les fitxes i els botons de contacte
funcionen sense compte. Només cal per a l'administració i per a les vacants.

Els comptes d'administració només els crea l'admin de plataforma (pantalla «Usuaris»).
Ningú es pot llevar a si mateix el rol de plataforma, desactivar-se ni esborrar-se, perquè
la plataforma no es quede sense administrador.

## Base de dades: taules noves

Cap fitxer modifica les taules de `01-esquema.sql`:

| Fitxer | Taules |
| --- | --- |
| `bd/02-usuaris.sql` | `usuari` |
| `bd/03-vacants-i-activacio.sql` | `registre_desactivat` (+ funció `actiu`), `categoria_ocupacio`, `vacant` |

En una BD que ja existix, apliqueu els dos (en ordre) i torneu a arrancar l'API:

```bash
docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/02-usuaris.sql
docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/03-vacants-i-activacio.sql
docker compose up -d --build
```

### La taula `usuari`

`bd/02-usuaris.sql` crea la taula `usuari` i **no modifica cap taula** de `01-esquema.sql`.

| Columna | Per a què |
| --- | --- |
| `nom`, `correu` | el correu és únic (sense distingir majúscules) |
| `contrasenya_hash` | **BCrypt**: mai es guarda la contrasenya |
| `rol` | un dels quatre codis (CHECK) |
| `municipi_id` | obligatori per a l'admin d'ajuntament i buit per a la resta (CHECK) |
| `entitat_id` | obligatori per a l'admin d'entitat i buit per a la resta (CHECK) |
| `actiu` | un compte desactivat no pot entrar ni fer res, encara que tinga un token |

- **BD nova** (`docker compose down -v` i `up`): Docker l'executa sol després de l'esquema.
- **BD que ja teniu**: apliqueu 02 i 03 amb les ordres de dalt (no es perd res i es poden repetir).
  **Sense el 03, la consulta pública respon 503**, perquè les consultes fan servir la funció `actiu()`.

## Esborrar un centre

Esborrar és definitiu (per a amagar-lo sense perdre res, desactiveu-lo). Amb el centre s'esborra
tot el que en depén:

- els seus contactes i horaris;
- les vacants publicades en aquest centre;
- els enllaços amb els serveis que s'hi feien, i les prestacions (entitat + servei) que només es
  feien en aquest centre, amb els seus horaris. Si l'entitat presta el servei també en altres centres,
  la prestació es queda.

L'app ho avisa en el diàleg de confirmació.

## Activar i desactivar (centres, serveis, entitats i vacants)

A les llistes d'administració, cada fila té un **interruptor**. Un registre desactivat:

- **no ix a la consulta pública**: ni al mapa, ni a Kevin, ni a les llistes; la seua fitxa respon 404;
- **no s'esborra**: continua a l'administració (atenuat i amb l'etiqueta «Desactivat») i es pot tornar a activar;
- per a les vacants: una vacant desactivada o amb la data límit passada no ix a Kevin.

Qui pot: el mateix que pot modificar-lo (centres: plataforma, ajuntament del municipi o entitat
titular/gestora; entitats: plataforma o la mateixa entitat; serveis: plataforma; vacants: qui la gestiona).

A la BD no es toca cap taula existent: els desactivats es guarden a la taula nova
`registre_desactivat` (si hi ha fila, està desactivat) i la consulta pública fa servir la funció
`actiu('centre', id)`. Fitxer: `bd/03-vacants-i-activacio.sql`.

## Vacants d'ocupació

- **Publiquen**: l'admin d'ajuntament (al seu municipi) i l'admin d'entitat (a nom de la seua entitat,
  en un municipi o en un dels seus centres). L'admin de plataforma les veu i gestiona totes.
- **Lloc de treball**: llista tancada (`categoria_ocupacio`): cures, educació, neteja, hostaleria,
  comerç, administració, agricultura, logística, indústria, construcció i altres.
- **Kevin**: amb un buscador d'ocupació amb sessió, a dalt del panell es tria **Serveis | Vacants**.
  A «Vacants» pregunta **on** (municipi) i **de què** (lloc de treball); les opcions i els números
  ixen de les vacants obertes. Cada vacant obri la seua fitxa, amb «Trucar» o «Correu» per a apuntar-se.
- **Només buscadors amb sessió**: `GET /api/vacants` respon 401 sense sessió i 403 a altres rols.

## Usuaris de prova

En arrancar, l'API crea l'**admin de plataforma** si la taula està buida. Amb `USUARIS_DEMO=true`
(per defecte a `docker-compose.yml`) i una `USUARIS_DEMO_CONTRASENYA` pròpia també crea un usuari de
prova de cada rol. Amb la contrasenya que està escrita al repositori no els crea (ho avisa al registre):

| Correu | Contrasenya | Rol |
| --- | --- | --- |
| `admin@ribera.local` | `admin1234` | Admin plataforma |
| `ajuntament@ribera.local` | la vostra | Admin ajuntament de **Sueca** |
| `entitat@ribera.local` | la vostra | Admin de l'entitat titular de més centres |
| `persona@ribera.local` | la vostra | Buscador d'ocupació |

Amb `DADES_DEMO=true` (també per defecte a Docker) es crea el **centre de prova**
«Centre de proves (placeholder)» a Sueca, de l'entitat de `entitat@ribera.local`, amb punt al mapa,
telèfon i correu, i tres **vacants de prova** (una de l'ajuntament de Sueca, una al centre de prova
i una a Cullera). Serveixen per a provar l'edició, l'activar/desactivar i Kevin amb vacants. Es poden
esborrar des de l'administració i no es tornen a crear si ja n'hi ha.

Es canvien amb les variables `ADMIN_CORREU`, `ADMIN_CONTRASENYA`, `USUARIS_DEMO`, `DADES_DEMO`,
`USUARIS_DEMO_CONTRASENYA` i `JWT_SECRET` (en un `.env` al costat de `docker-compose.yml`).
Fora de classe: `USUARIS_DEMO=false` i una `JWT_SECRET` pròpia d'almenys 32 caràcters. Si `JWT_SECRET`
és la del repositori, l'API en genera una d'aleatòria: funciona, però cal tornar a entrar a cada reinici.
Els usuaris que ja existixen a la BD no es toquen: es canvien o s'esborren des de l'app.

## Com funciona la sessió

```
App                                   API (Spring Security)                     BD
 │ POST /api/auth/login {correu, contrasenya}                                    │
 │ ────────────────────────────────▶  compara amb el hash BCrypt  ─────────────▶ │
 │ ◀──────────── {token, usuari}      crea un JWT (id + rol, 8 h)                 │
 │                                                                               │
 │ GET /api/admin/centres                                                        │
 │ Authorization: Bearer <token>  ──▶ 1. firma i caducitat del token → si no, 401 │
 │                                    2. rol permés per a la ruta  → si no, 403   │
 │                                    3. el servei llig l'usuari de la BD:        │
 │                                       actiu? municipi? entitat?   → àmbit     │
 │ ◀──────────── només els centres del seu municipi                               │
```

- **Token JWT** signat amb `JWT_SECRET` (HS256). Porta l'id de l'usuari i el rol, i caduca al
  cap de `JWT_HORES` (8 per defecte). El servidor no guarda sessions.
- **Límit d'intents**: després de 5 logins incorrectes amb el mateix correu i la mateixa IP, `429`
  durant 5 minuts (`LimitIntents`, en memòria).
- **Dos controls a l'API**:
  1. `SeguretatConfig` (Spring Security) decidix quins rols poden entrar a cada ruta.
  2. Cada servei comprova l'**àmbit**: el municipi de l'ajuntament i l'entitat de l'entitat, llegits
     de la BD a cada petició. Si l'admin de plataforma canvia o desactiva un usuari, s'aplica de seguida.
- **A l'app**, la sessió viu en memòria (`GestorSesion`, un `ValueNotifier` com el del contrast).
  En tancar l'app cal tornar a entrar.

## Rutes noves de l'API

| Ruta | Rols | Fa |
| --- | --- | --- |
| `POST /api/auth/login` | públic | `{correu, contrasenya}` → `{token, usuari}` |
| `POST /api/auth/registre` | públic | `{nom, correu, contrasenya}` → compte de buscador d'ocupació (201) |
| `GET /api/auth/jo` | amb sessió | l'usuari de la sessió |
| `PUT /api/auth/contrasenya` | amb sessió | `{actual, nova}` (204) |
| `GET /api/catalegs` | públic | municipis, tipus de centre, formes jurídiques i col·lectius |
| `GET·POST /api/admin/centres`, `PUT·DELETE /api/admin/centres/{id}` | plataforma, ajuntament, entitat | centres del seu àmbit |
| `GET·POST /api/admin/entitats`, `PUT·DELETE /api/admin/entitats/{id}` | plataforma, entitat | entitat: només llistar i modificar la seua |
| `POST /api/admin/serveis`, `PUT·DELETE /api/admin/serveis/{id}` | plataforma | el catàleg de serveis (la lectura és `GET /api/serveis`) |
| `GET·POST /api/admin/entitats/{id}/prestacions` | plataforma, entitat | serveis que presta l'entitat |
| `PUT·DELETE /api/admin/prestacions/{id}` | plataforma, entitat | canviar els centres o deixar de prestar-lo |
| `GET·POST /api/admin/usuaris`, `PUT·DELETE /api/admin/usuaris/{id}` | plataforma | usuaris i rols |
| `GET /api/admin/serveis`, `GET /api/admin/serveis/{id}` | plataforma | serveis, també els desactivats |
| `PUT /api/admin/{centres,entitats,serveis,vacants}/{id}/actiu` | segons el registre | `{"actiu": false}` desactiva, `true` activa |
| `GET·POST /api/admin/vacants`, `PUT·DELETE /api/admin/vacants/{id}` | plataforma, ajuntament, entitat | vacants del seu àmbit |
| `GET /api/vacants?municipi=&categoria=`, `GET /api/vacants/{id}` | buscador d'ocupació | vacants obertes (Kevin) |

Exemples de cossos i codis d'error a [CONTRACTE.md](CONTRACTE.md#administració).
Totes es poden provar a `http://localhost:8080/swagger-ui.html` (botó **Authorize** amb el token).

## Pantalles de l'app

Al mapa, a la barra de dalt, hi ha un botó nou de **compte** (al costat del d'accessibilitat).
Si hi ha sessió iniciada, el botó es veu ple.

| Pantalla | Rols | Què s'hi fa |
| --- | --- | --- |
| Iniciar sessió / Crear un compte | tothom | entrar; registrar-se com a buscador d'ocupació |
| El meu compte | amb sessió | dades i rol, canviar la contrasenya, tancar la sessió; botó al panell si és admin |
| Panell d'administració | els 3 admins | opcions segons el rol |
| Centres + formulari | els 3 admins | llista amb cerca, crear, modificar, esborrar |
| Entitats + formulari | plataforma (totes), entitat (la seua) | |
| Serveis que presta | plataforma, entitat | afegir un servei i triar en quins centres |
| Serveis + formulari | plataforma | dades i col·lectius |
| Usuaris + formulari | plataforma | rol; municipi o entitat segons el rol; actiu |
| Vacants + formulari | plataforma, ajuntament, entitat | títol, lloc de treball, municipi, centre, places, contacte, data límit |
| La meua entitat | entitat | s'obri directament el formulari de la seua entitat (amb l'interruptor «Visible a la consulta») |
| Fitxa de vacant | buscador d'ocupació | des de Kevin → Vacants |

En canviar la contrasenya (i en registrar-se) cal escriure la nova **dues vegades**.

**Protecció per rol a l'app.** Cada pantalla d'administració està embolicada en
`PantallaProtegida(roles: …)` (`lib/ui/sesion/`). Els rols de cada pantalla són a `permisos.dart`:

- sense sessió → ensenya «Iniciar sessió» i, en entrar, la pantalla que s'havia demanat;
- amb un rol que no toca → «Sense permís»;
- si l'API respon 401 (token caducat), es tanca la sessió i torna a demanar-la.

La protecció de l'app és per comoditat. La que compta és la de l'API: encara que algú
fera la petició a mà, l'API no el deixaria passar.

### Estructura del codi nou (Flutter)

```
lib/
├── domain/entities/      rol, usuario, sesion, catalogos, prestacion_admin, datos_admin
├── domain/repositories/  repositorio_cuenta, repositorio_admin (contractes)
├── data/repositories/    repositorio_cuenta_api, repositorio_admin_api (REST amb el token)
├── data/mappers/         conversor_admin
├── ui/sesion/            gestor_sesion, permisos, pantalla_protegida
├── ui/screens/cuenta/    pantalla_login, pantalla_registro, pantalla_cuenta
├── ui/screens/admin/     panel_admin, admin_* (llistes), formulario_* (formularis)
├── ui/widgets/admin/     lista_admin, campos_formulario, acciones_admin
└── ui/navigation/        navegacion_admin (crea les pantalles i injecta dependències)
```

No hi ha gestor d'estat: injecció pel constructor, `setState`, `FutureBuilder` i el
`ValueNotifier` de la sessió.

### Estructura del codi nou (API)

```
ribera/
├── config/       SeguretatConfig (rutes per rol, JWT, BCrypt), InicialitzadorUsuaris
├── controlador/  CompteControlador, CatalegControlador, Admin*Controlador
├── servei/       CompteServei, UsuariServei, Admin*Servei, PrestacioServei,
│                 Ambit (què pot tocar cada rol), Transaccio, excepcions 401/403/409
├── repositori/   UsuariRepositori, CatalegRepositori, PrestacioRepositori
│                 (+ insereix/actualitza/esborra als repositoris de centre, entitat i servei)
└── model/        Rol, Usuari, Sessio, Catalegs, PrestacioAdmin, peticio/* (cossos)
```

## Importador i canvis de l'administració

Abans, l'importador tornava a aplicar els fitxers a cada `docker compose up` i haguera desfet
els canvis fets des de l'administració. Ara, si la mateixa versió del paquet ja està carregada,
**no toca res**. Per a forçar-ho (perdent els canvis en els registres importats):

```bash
docker compose run --rm importador --torna-a-carregar
```

Quan l'administració esborra un registre importat, també n'esborra la identitat d'importació:
si es torna a carregar a la força, l'importador el crea de nou en lloc de fallar.

## Proves

- **API** (`AdminTest`, 11 proves; també activar/desactivar, vacants i esborrar un centre amb el que en depén): login correcte i incorrecte, 401 sense token o amb un token fals,
  403 per rol, l'àmbit de l'ajuntament (Sueca) i de l'entitat, plataforma amb entitats, serveis i
  usuaris (correu repetit 409, entitat amb usuaris no es pot esborrar 409, compte desactivat que
  deixa d'entrar), registre i canvi de contrasenya, desactivats que no ixen a la consulta pública,
vacants per rol i Kevin amb filtres. En total, **39 proves** passen.
- **Flutter** (`test/admin_test.dart`): el login guarda la sessió, les peticions porten el token,
  401 = sessió caducada i 403 no, i un 204 sense cos no és un error.

## Què queda per a més endavant

- Editar **contactes i horaris** des de l'administració (ara només les dades principals).
- Recordar la sessió en tancar l'app (caldria guardar el token al dispositiu).
- Recuperar la contrasenya per correu.
- Que el buscador d'ocupació puga guardar vacants o apuntar-se des de l'app (ara contacta per telèfon o correu).
