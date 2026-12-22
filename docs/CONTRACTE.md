# Contracte de l'API · Connectant la Ribera

La consulta pública és de només lectura: totes les rutes són `GET` i no necessiten sessió.
L'administració (escriptura, amb sessió i per rol) és a la secció [Administració](#administració).
Totes les respostes són JSON (UTF-8).
Els camps sense valor **no s'envien** (per exemple, un centre sense gestor no porta `gestor`).

## Rutes

| Ruta | Paràmetres opcionals (combinables) | 200 torna |
| --- | --- | --- |
| `/api/centres` | `servei`, `collectiu`, `municipi`, `tipus` (ids) | llista de centres |
| `/api/centres/{id}` | — | fitxa del centre |
| `/api/serveis` | `collectiu`, `municipi`, `tipus` (ids) | llista de serveis amb `collectius`, `municipis` i `tipusCentre` |
| `/api/serveis/{id}` | — | fitxa del servei amb `prestacions` |
| `/api/entitats` | — | llista d'entitats |
| `/api/entitats/{id}` | — | fitxa de l'entitat |

### Com es combinen els filtres

Tots els filtres es resolen a PostgreSQL i s'han de complir **alhora**:

- `collectiu`: el servei s'adreça a aquest col·lectiu (`servei_collectiu`).
- `municipi` i `tipus`: el servei es presta en un centre d'aquest municipi i d'aquest tipus,
  **el mateix centre** (servei → prestació → prestacio_centre → centre). Ubicació no és cobertura.
- `servei` (només centres): al centre es fa aquest servei.

Exemples amb les dades del sprint (`comprovacions.json`):

| Petició | Resultat |
| --- | --- |
| `/api/serveis?municipi={Cullera}` | SER12, SER21, SER23 |
| `/api/serveis?collectiu={COL_SMG}&municipi={Cullera}` | `[]` (200, llista buida) |
| `/api/serveis?collectiu={COL_SMG}&municipi={Sueca}` | SER16, SER17 |
| `/api/centres?municipi={Sueca}&tipus={TC04}` | CEN01, CEN04, CEN08, CEN09, CEN13 |
| `/api/centres?collectiu={COL_MAJORS}` | CEN05 |

Els ids els genera PostgreSQL; el camp `codi` de cada resposta és el codi d'origen dels fitxers.

## Exemples de resposta

`GET /api/centres` (un element):

```json
{
  "id": 4,
  "codi": "CEN04",
  "nom": "Asil d’ancians de Sueca",
  "tipus": { "id": 4, "nom": "Centre residencial" },
  "adreca": "Avda del Mar, 2",
  "municipi": { "id": 47, "nom": "Sueca" },
  "codiPostal": "46410",
  "latitud": 39.206846,
  "longitud": -0.309042,
  "precisioPunt": "portal"
}
```

`GET /api/serveis/{id}` (abreujat):

```json
{
  "id": 12,
  "codi": "SER12",
  "nom": "Atenció a persones majors — CEAM Cullera",
  "collectius": [{ "id": 1, "nom": "Persones majors" }],
  "contactes": [{ "tipus": "telèfon", "valor": "…" }],
  "horaris": [{ "tipus": "…", "descripcio": "amb cita" }],
  "prestacions": [
    { "entitat": { "id": 2, "nom": "Generalitat Valenciana" },
      "centres": [{ "id": 5, "nom": "CEAM de Cullera" }] }
  ]
}
```

Els horaris de la fitxa de servei s'obtenen de les seues prestacions (`horari.prestacio_id`).
La resposta manté el camp `horaris` al nivell del servei, sense canviar el contracte de Flutter.

## Salut i documentació

| Ruta | Resposta |
| --- | --- |
| `GET /api/salut` | `200 {"estat":"correcte"}` si l'API pot consultar PostgreSQL; si no, `503` |
| `GET /v3/api-docs` | descripció OpenAPI 3 de totes les rutes i esquemes (JSON), generada per springdoc |
| `GET /swagger-ui.html` | pàgina Swagger UI per a provar les rutes des del navegador |

## Codis d'estat

| Codi | Quan | Cos |
| --- | --- | --- |
| **200** | Tot bé. Una llista pot ser buida: **no és un error**. | les dades |
| **400** | Un paràmetre no és un número o no és positiu (`/api/centres/abc`, `?municipi=Cullera`, `/api/serveis/-3`). | `{"error": "El paràmetre «municipi» ha de ser un número"}` |
| **404** | L'id no existeix (`/api/centres/999999`) o la ruta no existeix. | `{"error": "No existeix cap centre amb l'id 999999"}` |
| **405** | Un mètode que la ruta no té (per exemple, `POST /api/centres`: per a crear és `/api/admin/centres`). | `{"error": "Mètode no permés en aquesta ruta"}` |
| **503** | La base de dades no respon o la consulta falla. El detall s'escriu al registre del servidor, no a la resposta. | `{"error": "El servei no està disponible ara mateix. Torna-ho a provar més tard."}` |
| **500** | Qualsevol altre error inesperat, també sense detalls. | `{"error": "Error intern del servidor. Torna-ho a provar més tard."}` |

## Com ho interpreta l'app

`ServeiHttp` convertix qualsevol codi diferent de 200 en un `ErrorApi` amb el missatge del
camp `error`; si no pot connectar, el missatge és «No s'ha pogut connectar amb l'API».
`ambDades` mostra aquest missatge a la pantalla. Una llista buida es mostra com a resultat
(«Cap servei complix totes les respostes»), no com a error.

Ho comproven `ApiTest` (Java) i `repositorios_test.dart` (Flutter).

## Administració

Detall dels rols i de com funciona la sessió a [ADMINISTRACIO.md](ADMINISTRACIO.md).
Les rutes `/api/admin/**`, `/api/auth/jo` i `/api/auth/contrasenya` necessiten la capçalera
`Authorization: Bearer <token>`.

### Iniciar sessió

```http
POST /api/auth/login
{"correu": "ajuntament@ribera.local", "contrasenya": "la-vostra"}
```

```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "usuari": {"id": 2, "nom": "Ajuntament de Sueca (prova)", "correu": "ajuntament@ribera.local",
             "rol": "ADMIN_AJUNTAMENT", "municipi": {"id": 40, "nom": "Sueca"}, "actiu": true}
}
```

Després de 5 intents incorrectes amb el mateix correu des de la mateixa IP: `429` durant 5 minuts, amb
`{"error": "Massa intents. Torna-ho a provar d'ací a 5 min"}` i la capçalera `Retry-After` (segons).

`POST /api/auth/registre` amb `{"nom", "correu", "contrasenya"}` torna el mateix (201), sempre amb
`"rol": "BUSCADOR_OCUPACIO"`. La contrasenya ha de tindre entre 8 i 72 caràcters.

### Cossos per a crear i modificar

Un camp absent o `null` queda buit. En modificar s'envien totes les dades (substituïx les anteriors).

| Ruta | Cos |
| --- | --- |
| centres | `{"nom"*, "tipusId", "titularId", "gestorId", "adreca", "municipiId", "codiPostal", "latitud", "longitud"}` |
| entitats | `{"nom"*, "formaJuridicaId", "sector", "adreca", "municipiId", "codiPostal"}` |
| serveis | `{"nom"*, "descripcio", "modalitat", "viaAcces", "cobertura", "observacions", "collectiuIds": [ids]}` |
| prestacions (crear) | `{"serveiId"*, "centreIds": [ids]}` |
| prestacions (modificar) | `{"centreIds": [ids]}` |
| usuaris | `{"nom"*, "correu"*, "contrasenya", "rol"*, "municipiId", "entitatId", "actiu"}` |
| vacants | `{"titol"*, "categoriaId"*, "municipiId", "centreId", "descripcio", "places", "contacte", "dataLimit": "AAAA-MM-DD"}` |
| activar / desactivar | `{"actiu": true}` o `{"actiu": false}` a `PUT .../{id}/actiu` |

\* obligatori. Latitud i longitud van juntes o no hi van. En modificar un usuari, una contrasenya
buida no la canvia.

Respostes: crear → **201** amb el registre; modificar → **200** amb el registre; esborrar → **204** sense cos.

### Codis d'estat de l'administració

| Codi | Quan | Exemple de cos |
| --- | --- | --- |
| **400** | Falta un camp obligatori o un valor no és vàlid. | `{"error": "El camp «nom» és obligatori"}` |
| **401** | Sense token, token fals o caducat, o login incorrecte. | `{"error": "Cal iniciar sessió (o la sessió ha caducat)"}` |
| **403** | El rol no pot entrar a la ruta, o el registre no és del seu àmbit. | `{"error": "Aquest centre no és del teu àmbit"}` |
| **404** | El registre no existix. | `{"error": "No existix cap centre amb l'id 99"}` |
| **409** | Correu repetit, o registres relacionats que impedixen esborrar. | `{"error": "Ja hi ha un compte amb aquest correu"}` |

### Registres desactivats i vacants

- Un centre, servei o entitat **desactivat** no ix a cap ruta pública (llistes, filtres, fitxes → 404,
  ni dins de la fitxa d'un altre). Les respostes públiques no porten el camp `actiu`; les de
  l'administració sí (`"actiu": false`).
- `GET /api/catalegs` porta també `categoriesOcupacio`.
- `GET /api/vacants` (només `BUSCADOR_OCUPACIO`) torna les vacants actives i no caducades:

```json
[{"id": 2, "titol": "Gerocultor/a (prova)", "categoria": {"id": 1, "nom": "Atenció sociosanitària i cures"},
  "municipi": {"id": 47, "nom": "Sueca"}, "entitat": {"id": 1, "nom": "..."},
  "centre": {"id": 22, "nom": "Centre de proves (placeholder)"}, "places": 2,
  "contacte": "960000000", "dataLimit": "2027-02-19"}]
```

