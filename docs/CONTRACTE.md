# Contracte de l'API · Connectant la Ribera

API de només lectura. Totes les rutes són `GET` i totes les respostes són JSON (UTF-8).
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
| **405** | Un mètode que no és GET (l'API només consulta). | `{"error": "Mètode no permés: l'API només accepta GET"}` |
| **503** | La base de dades no respon o la consulta falla. El detall s'escriu al registre del servidor, no a la resposta. | `{"error": "El servei no està disponible ara mateix. Torna-ho a provar més tard."}` |
| **500** | Qualsevol altre error inesperat, també sense detalls. | `{"error": "Error intern del servidor. Torna-ho a provar més tard."}` |

## Com ho interpreta l'app

`ServeiHttp` convertix qualsevol codi diferent de 200 en un `ErrorApi` amb el missatge del
camp `error`; si no pot connectar, el missatge és «No s'ha pogut connectar amb l'API».
`ambDades` mostra aquest missatge a la pantalla. Una llista buida es mostra com a resultat
(«Cap servei complix totes les respostes»), no com a error.

Ho comproven `ApiTest` (Java) i `repositorios_test.dart` (Flutter).
