# Guia de desenvolupament · Connectant la Ribera (part d'usuari)

**Objectiu del Sprint 1:** integrar les dades proporcionades (XML, CSV, JSON) en PostgreSQL,
servir-les amb una API Javalin/JDBC per capes i consultar-les des d'un client Flutter amb
mapa, assistent i fitxes. Tot el codi, la interfície i la documentació són en valencià.

Documents relacionats:
[arquitectura (C4 i UML)](ARQUITECTURA.md) ·
[model de dades (E/R amb cardinalitats)](MODEL-DADES.md) ·
[contracte de l'API](CONTRACTE.md) ·
[tauler del sprint](TAULER.md)

## Estructura

```
AppRibera/
├── docker-compose.yml        → contenidors bd, importador i api
├── bd/01-esquema.sql         → taules de la base de dades
├── dades/sprint-1/           → fitxers originals del sprint (no es modifiquen)
├── dades/complements/        → coordenades documentades (CartoCiudad) per al mapa
├── api/src/main/java/ribera/
│   ├── Aplicacio.java        → main de l'API: munta les capes i arranca Javalin
│   ├── controlador/          → rutes HTTP, paràmetres i GestorErrors (400/404/500)
│   ├── servei/               → lògica: valida, junta dades, NoTrobatException
│   ├── repositori/           → SQL amb JDBC; BaseDades obri i tanca els recursos
│   ├── model/                → entitats (records): Centre, Servei, Entitat, Referencia...
│   └── importador/           → main de l'importador, lectors CSV/XML/JSON
├── app/lib/
│   ├── main.dart             → composición de dependencias y arranque
│   ├── config/               → URL e idioma inicial
│   ├── domain/               → entidades, contratos, errores y lógica del asistente
│   ├── data/                 → HTTP, conversores JSON e implementaciones REST
│   └── ui/                   → pantallas, widgets, navegación, tema e idiomas
└── docs/                     → aquesta guia, diagrames i contracte
```

## Com arrancar el projecte

```bash
docker compose up -d --build          # bd + importador + api
docker compose logs importador        # què ha importat
cd app && flutter run -d chrome       # client web
```

L'API queda a `http://localhost:8080`. PostgreSQL s'exposa al port **15432** de l'ordinador
(per no xocar amb un PostgreSQL instal·lat a Windows): a pgAdmin, `localhost:15432`, base de
dades, usuari i contrasenya `ribera`.

## Dos programes Java: importador i API

Són el mateix `api.jar`, però programes independents amb el seu `main`.

### Importador (`ribera.importador.Importador`)

Aplicació de consola que carrega els fitxers i acaba. No depén de Javalin.

1. **Lectors** (parseig): `LectorCsv` (catàlegs, territori, punts), `LectorXml` (entitats) i
   `LectorJson` (centres, serveis) convertixen cada fitxer en entitats del model. Primer es
   lligen tots els fitxers: si un no es pot llegir, no s'ha tocat la base de dades.
2. **Importador** (coordinació): guarda en l'ordre correcte (catàlegs → territori → entitats
   → centres → serveis → punts), resol cada codi a l'id generat i ho fa tot en una
   transacció.
3. **ImportacioRepositori** (SQL): els INSERT i UPDATE.

**Política de repetició.** L'importador s'executa cada vegada que s'arranca Docker:

- Cada registre es busca pel seu codi a `identitat_importacio`. Si ja existeix, s'actualitza
  el mateix id; si no, s'inserix. No es duplica res.
- En actualitzar, un null del fitxer no esborra una dada que ja tenim (`COALESCE`): no es
  perden correccions fetes a la base de dades.
- Relacions (prestació, prestació–centre, servei–col·lectiu) i fills (contactes, horaris)
  només s'afegixen si no hi són.
- Si una càrrega falla a mitges, la transacció la desfà sencera; en tornar a executar-la
  es completa.

**Referència errònia.** Si un codi no existeix, la importació s'atura i diu el fitxer i el
camí exacte, per exemple
`serveis.json · serveis[10].prestacions[0].centres[0].centre_codi: codi desconegut CEN99`.
No es fabriquen registres.

### API (`ribera.Aplicacio`)

```
controlador → servei → repositori → BaseDades → PostgreSQL
                                  ↘ model (entitats)
```

- **Controlador**: llig la ruta i els paràmetres, crida el servei i torna JSON.
- **Servei**: valida (ids positius), demana dades als repositoris i les junta en la fitxa.
  Si no troba el registre, llança `NoTrobatException`.
- **Repositori**: una consulta SQL amb paràmetres (`?`) per mètode; convertix cada fila del
  `ResultSet` en una entitat.
- **BaseDades**: obri la connexió, la sentència i el `ResultSet` amb `try-with-resources`,
  que els tanca encara que hi haja un error.
- **GestorErrors**: convertix les excepcions en 400, 404 o 500, sempre en JSON.

Les dependències es passen per constructor a `Aplicacio.crea(bd)`.

## Recorregut d'una consulta: salut mental greu a Cullera

1. **App** — Kevin: l'usuari tria «Persones amb problemes de salut mental greu» i «Cullera».
   `_solicitar()` crida `repositorio.obtenerServicios(colectivo: 5, municipio: 12)` (ids d'exemple).
2. **Repositori (Dart)** → `ServicioHttp.get('/api/serveis', parametros: {...})` →
   `GET /api/serveis?collectiu=5&municipi=12`.
3. **ServeiControlador** llig els paràmetres i crea un `Filtre`.
4. **ServeiServei** valida el filtre i crida `ServeiRepositori.tots(filtre)`.
5. **ServeiRepositori** afig a l'SQL un `EXISTS` per al col·lectiu i un altre per al municipi
   (servei → prestació → prestacio_centre → centre) i executa la consulta.
6. Cap servei complix les dues coses: la resposta és **200 amb `[]`**.
7. L'app ho mostra com «Cap servei complix totes les respostes» i permet tornar arrere.

## App

- **Injecció**: `main()` crea `ServicioHttp` i tres repositoris REST, injectats per constructor.
  Les pantalles depenen dels contractes de `domain/repositories/`. Les pantalles no fan peticions HTTP directament.
- **Estat**: només `StatefulWidget`, `setState` i `FutureBuilder` (helper `cargaDatos`).
- **Kevin**: cada resposta és un filtre de l'API. Es pot veure el resultat en qualsevol
  moment, continuar filtrant encara que en queden pocs i tornar arrere: les respostes es
  conserven i es mostren marcades.
- **Mapa**: si les imatges d'OpenStreetMap no carreguen, un avís ho diu i els punts, la
  llista i les fitxes funcionen igual. Els centres sense punt s'obrin des d'un botó del mapa
  i des de la llista.

## Proves

| Proves | Què comproven |
| --- | --- |
| `LectorCsvTest` | comes dins de cometes, `\N` = null, files mal formades |
| `ImportadorTest` | recomptes del manifest, 17 punts, segona càrrega sense duplicats, correcció no esborrada, codi erroni amb camí i rollback |
| `ApiTest` | conjunts de `comprovacions.json` per l'API, llista buida = 200, 400, 404 i 500 en JSON |
| `conversores_test.dart` | JSON → entitats, camps absents |
| `repositorios_test.dart` | el repositori amb un client HTTP fals: paràmetres enviats, llista buida, 404 → ErrorApi |

Ordres al [README](../README.md#proves).

## Decisions preses

- Plataforma principal de prova: **Flutter web**; URL de l'API per defecte `http://localhost:8080`.
- No hi ha login ni edició (sense part d'administrador): l'API només consulta.
- Sense gestors d'estat: injecció per constructor, `setState` i `FutureBuilder`.
- Els filtres es fan a l'API, no a l'app.
- Les coordenades desconegudes queden nul·les. Mai s'usa `(0,0)`.
- No s'inventen dades: titulars i gestors que no consten queden buits; un servei sense
  prestador no rep una prestació inventada.
