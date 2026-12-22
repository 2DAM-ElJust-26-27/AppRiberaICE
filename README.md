# AppRibera · Connectant la Ribera

Projecte Intermodular 2DAM · Iker Camarena | Carlos Collado | Eric Miñana

Directori comarcal de serveis socials i comunitaris de la Ribera Alta i la Ribera Baixa.
La **consulta** (mapa, assistent Kevin i fitxes) és pública i no necessita compte. A més, hi ha
**administració per rols** (plataforma, ajuntament i entitat) i **vacants d'ocupació** per a les
persones que busquen feina, amb inici de sessió opcional.

| Capa | Tecnologia | Carpeta |
| --- | --- | --- |
| Base de dades | PostgreSQL 16 | [`bd/`](bd) |
| API + importador de consola | Java 21 · Spring Boot 4.2 · JDBC (Gradle) | [`api/`](api) |
| Client | Flutter · Web i Android (estat amb `StatefulWidget` + `setState`, sense gestors d'estat) | [`app/`](app) |
| Servidor | Docker Compose | [`docker-compose.yml`](docker-compose.yml) |
| Dades del Sprint 1 | XML · CSV · JSON (amb `serveis.json` i `manifest.json` adaptats al nou esquema) | [`dades/sprint-1/`](dades/sprint-1) |
| Dades complementàries | punts de 16 centres geocodificats amb CartoCiudad (IGN/CNIG); el de CEN19 (Solimar — Sollana) corregit a mà | [`dades/complements/`](dades/complements) |

La planificació i les decisions estan a [`docs/GUIA.md`](docs/GUIA.md). Arquitectura (C4 i UML):
[`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md) · model de dades: [`docs/MODEL-DADES.md`](docs/MODEL-DADES.md) ·
contracte de l'API: [`docs/CONTRACTE.md`](docs/CONTRACTE.md) · migració a Spring: [`docs/SPRING.md`](docs/SPRING.md) ·
administració per rols: [`docs/ADMINISTRACIO.md`](docs/ADMINISTRACIO.md) ·
capes de l'app Flutter: [`docs/FLUTTER-MODULAR.md`](docs/FLUTTER-MODULAR.md).

## Arrencada ràpida

### 1. Servidor (BD + API)

Cal tindre Docker en marxa (Docker Desktop o Docker Engine amb el complement Docker Compose).
Executeu les ordres des de l’arrel del repositori. Els ports per defecte 15432 i 8080 han d’estar lliures.

Els noms dels contenidors, les imatges Java, la xarxa i el volum de dades es generen
a partir del nom del projecte Docker Compose (per defecte, el nom del directori).
Per defecte no cal crear cap fitxer de configuració local. Si voleu canviar alguna cosa,
creeu un fitxer `.env` a l’arrel del repositori. Variables que es poden posar:

| Variable | Per defecte | Per a què |
| --- | --- | --- |
| `PUERTO_BD` · `PUERTO_API` | 15432 · 8080 | ports de l'ordinador |
| `ADMIN_CORREU` · `ADMIN_CONTRASENYA` | `admin@ribera.local` · `admin1234` | primer admin de plataforma |
| `USUARIS_DEMO` · `USUARIS_DEMO_CONTRASENYA` | `true` · `ribera1234` | un usuari de prova de cada rol; amb la contrasenya per defecte **no es creen**: poseu-ne una de pròpia |
| `DADES_DEMO` | `true` | centre de prova (placeholder) i tres vacants de prova |
| `JWT_SECRET` | aleatòria | clau dels tokens (almenys 32 caràcters); sense una de pròpia, les sessions es tanquen en reiniciar l'API |
| `CORS_ORIGENS` | `*` | orígens que poden cridar l'API des del navegador |

Per exemple, per a no crear el centre ni les vacants de prova:

```bash
printf 'DADES_DEMO=false\n' > .env
```

Si ja teniu un `.env`, editeu-lo en lloc de sobreescriure’l.

El fitxer `.env` és local i no s'ha de pujar a GitHub.

Utilitzeu l'ordre següent també després d'actualitzar el codi Java, en lloc d'arrancar
contenidors antics amb `docker start`.

```bash
docker compose up -d --build
```

- `bd`: PostgreSQL 16 al port **15432** (per defecte) de l'ordinador (BD `ribera`, usuari `ribera`, contrasenya `ribera`).
  Usem 15432 i no 5432 perquè no xoque amb un PostgreSQL instal·lat a Windows.
  La primera vegada executa `bd/01-esquema.sql`, `bd/02-usuaris.sql` i
  `bd/03-vacants-i-activacio.sql` i crea les taules.
- `importador`: aplicació de consola Java que carrega `dades/` a la base de dades i
  s'acaba. Si aquesta versió de les dades ja està carregada, no toca res, per a no desfer els
  canvis fets des de l'administració. Per a tornar-les a carregar:
  `docker compose run --rm importador --torna-a-carregar` (actualitza pel codi i no duplica).
  Si un codi no existeix, diu el fitxer i el camí i no guarda res. Per veure què ha fet:

```bash
docker compose logs importador
```

- `api`: API (Spring Boot) al port **8080** (per defecte). Arranca quan l'importador ha acabat i,
  la primera vegada, crea els usuaris de prova (i el centre i les vacants de prova si `DADES_DEMO=true`).

Comprova que funciona (amb el port per defecte): <http://localhost:8080/api/serveis>

```bash
docker compose ps -a
curl -f http://localhost:8080/api/serveis
```

Si heu canviat `PUERTO_API`, utilitzeu el port configurat també en les peticions i en Flutter.

#### Instal·lació independent per a comprovar una còpia del projecte

Si ja teniu una versió de l'aplicació amb Docker, podeu crear una instal·lació independent
amb un nom de projecte diferent i ports lliures, sense reutilitzar el volum original:

```bash
PUERTO_BD=15433 PUERTO_API=8081 docker compose -p ribera-prova up -d --build
docker compose -p ribera-prova ps -a
curl -f http://localhost:8081/api/serveis
```

El nom `ribera-prova` ha de ser nou si voleu comprovar una instal·lació des de zero.
Utilitzeu el mateix `-p ribera-prova` en les ordres de gestió d'aquesta instal·lació.
Per parar-la conservant les seues dades: `docker compose -p ribera-prova down`.
No elimineu els contenidors ni els volums del projecte anterior per resoldre conflictes.

PostgreSQL només executa els fitxers de `bd/` quan inicialitza un directori de dades buit.
Reconstruir la imatge no modifica automàticament les taules existents:

- Si la base de dades és d'abans de l'administració, apliqueu les taules noves (no es perd res):
  ```bash
  docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/02-usuaris.sql
  docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/03-vacants-i-activacio.sql
  docker compose up -d --build
  ```
  Sense el `03`, la consulta pública respon 503.
- Si té l’esquema encara més antic (taula `font` o `horari.servei_id`), feu una còpia de
  seguretat i seguiu primer la [guia de migració](docs/ACTUALIZACION-BD.md).

#### Coordenades dels centres

Els punts del mapa venen de `dades/complements/punts-centres.csv` (el de CEN19 · Solimar — Sollana
està corregit a mà). Per a canviar el punt d'un centre ja carregat, editeu-lo des de
l'administració (formulari del centre: latitud i longitud en graus decimals, Oest i Sud en negatiu).

Per parar el servidor conservant les dades: `docker compose down`.

**Atenció:** `docker compose down -v` elimina també el volum de PostgreSQL i totes les dades persistides. Utilitzeu-lo només per començar de zero.

### 2. App Flutter

Cal tindre Flutter instal·lat i Chrome disponible per a la versió web, o l’SDK d’Android i un emulador per a Android. El `pubspec.lock` actual indica Flutter >= 3.44.0 i Dart >= 3.13.0 (< 4.0.0).

Una sola pantalla: el **mapa** d’OpenStreetMap a pantalla completa, amb una barra que flota: baix al
mòbil i dalt a les pantalles amples (des de 720 px).

- **Barra**: Kevin (l'assistent), el botó de **compte** (👤) i el d'**accessibilitat** (♿).
  En tocar Kevin, la barra es desplega (cap amunt al mòbil, cap avall a les amples) amb les
  preguntes: per a qui és l'ajuda, en quin municipi i quin tipus de lloc. Cada resposta filtra a
  l'API i el mapa mostra els centres que queden.
  Les opcions porten una icona segons el tipus. Botons: tornar arrere, «Qualsevol» i «Veure els N serveis».
- **Vacants**: si ha iniciat sessió una persona que busca feina, dalt del panell de Kevin es tria
  **Serveis | Vacants**. A «Vacants» pregunta on busca feina i de què, i obri la fitxa de cada oferta.
- **Mapa**: en tocar un punt ix una targeta amb el nom, el tipus, l'adreça i «Veure la fitxa».
  Botons `+` i `−` i el crèdit «© OpenStreetMap». Si el mapa base no carrega, ix un avís amb el botó
  «Veure la llista»; des de la llista es torna amb «Veure el mapa».
- **Compte** (opcional): iniciar sessió, registrar-se com a buscador d'ocupació, canviar la
  contrasenya i, per als administradors, el **panell d'administració** (vegeu més avall).

**Fitxes** de centre, servei, entitat i vacant: nom gran, etiqueta de tipus i adreça; botons grans de
**Trucar**, **Correu** i **Com arribar** (aquest, a Google Maps; només si hi ha telèfon, correu o punt
al mapa); i les seccions (contactes, horaris, serveis, qui el gestiona...) en targetes.

**Accessibilitat** (botó ♿): obri una fulla amb
- **Alt contrast**: fons blanc, text negre i vores gruixudes.
- **Mida de la lletra**: Normal, Gran (+25 %) i Molt gran (+50 %), damunt de la mida que ja tinga el
  mòbil o el navegador. Amb la lletra gran, els botons de Kevin passen a anar un davall de l'altre.
- **Idioma**: valencià o castellà, sense reiniciar l'app. Els noms i les descripcions que venen de la
  base de dades no es tradueixen. (L'idioma inicial es tria amb `--dart-define=IDIOMA=es`.)

Els canvis s'apliquen al moment en tota l'app i duren fins que es tanca (no es guarden).

Sistema de disseny (a `app/lib/ui/theme/tema.dart` i `app/lib/ui/widgets/common/`): verd fosc per
a les accions, verd Ribera per a les icones; tres formes (píldora per a barres i botons, targeta
amb cantons de 16 per al contingut, cercle per als botons d'icona); botons d'almenys 48 px; espais
en múltiples de 8. Peces comunes: `BarraKevin`, `BotonCuenta`, `BotonAccesibilidad`, `PildoraFlotante`,
`TarjetaLista`, `TituloLista`, `AccionesFicha`, `Seccion`.

```bash
cd app
flutter pub get
flutter run -d chrome
```

Per defecte l'app usa l'API a `http://localhost:8080` en web i a `http://10.0.2.2:8080` en l’emulador Android. Si heu canviat `PUERTO_API`,
cal indicar el mateix port amb `--dart-define=API_URL=...`. Per exemple, per a la
instal·lació independent anterior: `flutter run -d chrome --dart-define=API_URL=http://localhost:8081`.
Altres exemples (port per defecte):

```bash
flutter run -d chrome --dart-define=API_URL=http://localhost:8080   # navegador
flutter run -d <id-emulador> --dart-define=API_URL=http://10.0.2.2:8080 # emulador Android
```

**Web publicada.** No cal compilar-la a mà: el `api/Dockerfile` compila l'app amb
`flutter build web --release` i la copia a la carpeta pública de Spring. Amb `docker compose up -d --build`
la web es veu a l'arrel del servidor (`http://localhost:8080/` o el domini de Coolify) i l'API continua a `/api/...`.
Quan la web es servix així, crida l'API del mateix domini, sense CORS.

El repositori ja inclou les plataformes web (`app/web/`) i Android (`app/android/`),
per tant no cal executar `flutter create` per a afegir Android.

Per executar en Android cal tindre l’SDK i un emulador configurats. Consulteu l’identificador amb `flutter devices` i substituïu `<id-emulador>` pel valor corresponent. Si Android bloqueja les peticions HTTP locals, cal permetre-les en la configuració de desenvolupament de l’aplicació.

#### Mòbil físic

En un mòbil de veritat `10.0.2.2` i `localhost` no apunten a l'ordinador.

**Opció més fàcil: pel cable USB.** Funciona amb qualsevol xarxa (també amb les dades del mòbil):

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:8080 tcp:8080
flutter run -d <id-del-mòbil> --dart-define=API_URL=http://localhost:8080
```

Cal repetir el `adb reverse` cada vegada que es desconnecta el cable. Si `adb` no és en aquesta
carpeta, la ruta de l'SDK ix amb `flutter doctor -v`.

**Opció per la xarxa:** cal la IP de l'ordinador a la xarxa local.

1. Activeu les opcions de desenvolupador i la **depuració USB** al mòbil i connecteu-lo per USB.
2. Mireu la IP de l'ordinador amb `ipconfig` («Dirección IPv4» de la Wi-Fi).
3. Comproveu des del navegador del mòbil que s'obri `http://<IP>:8080/api/centres`.
   Mòbil i ordinador han d'estar a la mateixa Wi-Fi. Si no carrega, permeteu el port 8080 al
   tallafocs de Windows (PowerShell com a administrador):

   ```powershell
   New-NetFirewallRule -DisplayName "API Ribera 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow
   ```

   Algunes xarxes (per exemple, la de l'institut) no deixen que els dispositius es comuniquen
   entre ells: en aquest cas, connecteu l'ordinador a la zona Wi-Fi del mòbil i torneu a mirar la IP.
4. Arranqueu l'app amb l'identificador que mostra `flutter devices`:

   ```bash
   flutter run -d <id-del-mòbil> --dart-define=API_URL=http://<IP>:8080
   ```

Per fer captures de l'app per a la memòria, amb el mòbil connectat:
`flutter screenshot -d <id-del-mòbil>` (la guarda a la carpeta actual).

## Administració per rols

Botó de **compte** a la barra de dalt del mapa → iniciar sessió → panell segons el rol.
La consulta pública no necessita sessió.

| Rol | Pot gestionar |
| --- | --- |
| Admin plataforma | tot: centres, entitats, serveis, prestacions i usuaris |
| Admin ajuntament | els centres i les vacants del seu municipi |
| Admin entitat | la seua entitat, els seus centres, els serveis que presta i les seues vacants |
| Buscador d'ocupació | el seu compte (registre lliure) i, a Kevin, la cerca de vacants per zona i lloc de treball |

Iniciar sessió és opcional: el mapa, Kevin, les fitxes i el contacte funcionen sense compte.
Centres, serveis, entitats i vacants es poden **desactivar** (no ixen a la consulta, però no s'esborren).

Usuaris de prova: `admin@ribera.local` / `admin1234` (es crea sol si no hi ha cap usuari; canvieu-ne la
contrasenya) i, si poseu una `USUARIS_DEMO_CONTRASENYA` pròpia al `.env`, `ajuntament@` (Sueca),
`entitat@` i `persona@ribera.local` amb eixa contrasenya. Amb `DADES_DEMO=true` i els usuaris de prova
també es crea un centre de prova («Centre de proves (placeholder)», a Sueca) i tres vacants de prova;
si no els voleu, poseu `DADES_DEMO=false` al `.env`. Si la base de dades ja existia, apliqueu abans
les taules noves (vegeu l'apartat del servidor).

Esborrar és definitiu: amb un centre s'esborren també els seus contactes, horaris, les vacants
publicades en aquest centre i els serveis que només s'hi feien. Per a amagar-lo sense perdre res, desactiveu-lo.

Detall (rols, token, rutes, pantalles i proves) a [`docs/ADMINISTRACIO.md`](docs/ADMINISTRACIO.md).

## API (consulta pública)

Capes: `controlador → servei → repositori → entitats`. Detall de paràmetres, exemples i codis
d'error a [`docs/CONTRACTE.md`](docs/CONTRACTE.md).

| Ruta | Què torna |
| --- | --- |
| `GET /api/centres?servei=&collectiu=&municipi=&tipus=` | centres; tots els filtres són opcionals i es combinen |
| `GET /api/centres/{id}` | fitxa: titular, gestor, contactes, horaris i serveis |
| `GET /api/serveis?collectiu=&municipi=&tipus=` | serveis amb els seus col·lectius, municipis i tipus de centre |
| `GET /api/serveis/{id}` | fitxa: col·lectius, contactes, horaris i prestacions (entitat i centres) |
| `GET /api/entitats` · `GET /api/entitats/{id}` | entitats i la seua fitxa |
| `GET /api/salut` | `{"estat":"correcte"}` si l'API arriba a la BD; 503 si no |

Els centres, serveis i entitats desactivats no ixen en cap d'aquestes rutes.

Errors en JSON `{"error": "..."}`: **400** paràmetre no vàlid, **404** no existeix, **503** la base
de dades no respon, **500** error inesperat (sense detalls interns). Una llista buida és un **200** amb `[]`.
A l'administració, a més: **401** sense sessió o login incorrecte, **403** el rol no ho permet i
**409** xoca amb les dades (correu repetit, registres relacionats). Rutes d'administració i de
vacants a [`docs/ADMINISTRACIO.md`](docs/ADMINISTRACIO.md).

Documentació OpenAPI generada per springdoc: `http://localhost:8080/swagger-ui.html` (pàgina per
a provar les rutes) i `http://localhost:8080/v3/api-docs` (JSON).

## Desenvolupament sense Docker

Cal tindre **Java 21** (JDK) i un PostgreSQL amb l'esquema de `bd/` creat; el més fàcil és fer
servir el de Docker (`docker compose up -d bd`, port 15432). No cal instal·lar Gradle: el
**Gradle Wrapper** (`gradlew`) baixa la versió del projecte la primera vegada.

```bash
cd api
cp variables_entorn.example variables_entorn      # i ajusteu-lo si cal
set -a; source variables_entorn; set +a           # PowerShell: vegeu la capçalera del fitxer

./gradlew :app:bootJar                            # Windows: .\gradlew.bat :app:bootJar

# 1. Importador (aplicació de consola): carrega o actualitza dades/
java -Dloader.main=ribera.importador.Importador -cp app/build/libs/api.jar \
     org.springframework.boot.loader.launch.PropertiesLauncher ../dades/sprint-1 ../dades/complements

# 2. API (Spring Boot)
./gradlew :app:bootRun                            # o: java -jar app/build/libs/api.jar
```

Variables d'entorn: `BD_URL`, `BD_USUARI`, `BD_CONTRASENYA` i `JWT_SECRET` (obligatòries: sense
elles l'API no arranca), `SERVER_PORT` (per defecte 8080), `CORS_ORIGENS` (per defecte `*`) i les
d'usuaris i dades de prova (`ADMIN_CORREU`, `ADMIN_CONTRASENYA`, `USUARIS_DEMO`,
`USUARIS_DEMO_CONTRASENYA`, `DADES_DEMO`). Totes són a `api/variables_entorn.example`.

## Proves

Les ordres següents parteixen de l’arrel del repositori. Si heu canviat `PUERTO_BD`, adapteu també el port de `BD_PROVES_URL`. Per a les proves d’integració Java, cal crear prèviament una base de dades separada, `ribera_proves`, amb permisos per a l’usuari configurat. Si s’utilitza el PostgreSQL de Docker, es pot crear així (només la primera vegada):

```bash
docker compose exec bd createdb -U ribera ribera_proves
```

**Atenció:** les proves d’integració eliminen i tornen a crear l’esquema `public` de la base indicada en `BD_PROVES_URL`. No utilitzeu la base de dades de l’aplicació. Si no es defineix aquesta variable, les proves d’integració s’ometen.

```bash
# Java: lector CSV i API sense BD (sempre) + importador i API (amb una BD de proves que s'esborra!)
cd api
BD_PROVES_URL=jdbc:postgresql://localhost:15432/ribera_proves ./gradlew :app:test
# PowerShell: $env:BD_PROVES_URL="jdbc:postgresql://localhost:15432/ribera_proves"; .\gradlew.bat :app:test

# Flutter (des de la carpeta api del pas anterior)
cd ../app
flutter pub get
flutter test
```

- **Java (39 proves):** recomptes de `manifest.json`, els conjunts de `comprovacions.json`
  demanats a l'API (filtres combinats), segona càrrega sense duplicats, correcció que no
  s'esborra, codi erroni amb el camí i rollback, errors 400/404/405 en JSON, 503 quan la BD
  no respon, `/api/salut` i la documentació OpenAPI. Administració (`AdminTest`): login, 401/403
  per rol, àmbit de l'ajuntament i de l'entitat, usuaris, activar/desactivar, vacants i esborrar
  un centre amb el que en depén.
- **Flutter:** JSON → entitats (`conversores_test.dart`), el repositori amb un client HTTP fals
  (`repositorios_test.dart`), sessió i administració amb el token (`admin_test.dart`) i les
  pantalles protegides per rol (`widget_test.dart`).

## Comprovacions de la instal·lació

Amb les dades inicials, els recomptes esperats són:

| Taules | Entitats | Centres | Serveis | Prestacions | Horaris |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 20 | 19 | 21 | 29 | 21 | 19 |

(20 taules = les 16 de les dades + `usuari`, `registre_desactivat`, `categoria_ocupacio` i `vacant`.
Amb `DADES_DEMO=true`, els centres són 22: el de prova.)

Per a comprovar els recomptes i repetir la importació (des de l’arrel del repositori):

```bash
docker compose exec -T bd psql -U ribera -d ribera -c "SELECT
    (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE') AS taules,
    (SELECT COUNT(*) FROM entitat) AS entitats,
    (SELECT COUNT(*) FROM centre) AS centres,
    (SELECT COUNT(*) FROM servei) AS serveis,
    (SELECT COUNT(*) FROM prestacio) AS prestacions,
    (SELECT COUNT(*) FROM horari) AS horaris;"
docker compose run --rm importador --torna-a-carregar
```

La segona importació de les mateixes dades no ha de crear registres nous ni alterar
els recomptes (sense `--torna-a-carregar`, l'importador diu que ja estan carregades i no fa res). Si heu usat `-p` per a la instal·lació, mantingueu el mateix nom de
projecte en totes les ordres.

La instal·lació, l’API (Spring Boot), la reimportació i l’app (web i Android, amb l'administració)
s’han comprovat amb Docker. Els diagrames PNG històrics es conserven (encara mostren l'API de
Javalin i no inclouen l'administració); el model Mermaid de
[`docs/MODEL-DADES.md`](docs/MODEL-DADES.md) reflecteix l’esquema de les dades de consulta i les
taules noves són a [`docs/ADMINISTRACIO.md`](docs/ADMINISTRACIO.md).
