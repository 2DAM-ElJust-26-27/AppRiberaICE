# AppRibera · Connectant la Ribera

Projecte Intermodular 2DAM · Iker Camarena | Carlos Collado | Eric Miñana

Directori comarcal de serveis socials i comunitaris de la Ribera Alta i la Ribera Baixa.
Aquest repositori conté **només la part d'usuari** (consulta): no hi ha part d'administració.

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
administració per rols: [`docs/ADMINISTRACIO.md`](docs/ADMINISTRACIO.md).

## Arrencada ràpida

### 1. Servidor (BD + API)

Cal tindre Docker en marxa (Docker Desktop o Docker Engine amb el complement Docker Compose).
Executeu les ordres des de l’arrel del repositori. Els ports per defecte 15432 i 8080 han d’estar lliures.

Els noms dels contenidors, les imatges Java, la xarxa i el volum de dades es generen
a partir del nom del projecte Docker Compose (per defecte, el nom del directori).
Per defecte no cal crear cap fitxer de configuració local. Si necessiteu altres ports,
creeu un fitxer `.env` a l’arrel del repositori amb els ports que vulgueu utilitzar (per exemple, si encara no existeix):

```bash
printf 'PUERTO_BD=15432\nPUERTO_API=8080\n' > .env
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
  La primera vegada executa `bd/01-esquema.sql` i crea les taules.
- `importador`: aplicació de consola Java que carrega `dades/` a la base de dades i
  s'acaba. Es pot repetir: la segona vegada actualitza els registres pel seu codi i no duplica
  res. Si un codi no existeix, diu el fitxer i el camí i no guarda res. Per veure què ha fet:

```bash
docker compose logs importador
```

- `api`: API al port **8080** (per defecte). Arranca quan l'importador ha acabat.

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

PostgreSQL només executa `bd/01-esquema.sql` quan inicialitza un directori de dades buit.
Reconstruir la imatge no modifica automàticament les taules existents. Si ja teniu
una base de dades amb l’esquema anterior (taula `font` o `horari.servei_id`), feu
una còpia de seguretat i seguiu la [guia de migració](docs/ACTUALIZACION-BD.md)
abans de reconstruir l’API.

#### Correcció de coordenades

El punt de **CEN19 · Solimar — Sollana** que donava CartoCiudad era només aproximat (topònim).
L'hem corregit a mà a `39°16'27.7"N 0°23'05.4"W`, és a dir **39.274361, -0.384833**
(precisió `manual`), en dos llocs:

- **Fitxer** `dades/complements/punts-centres.csv`, perquè una instal·lació nova el carregue bé.
- **Base de dades existent**, perquè l'importador només posa punts als centres que no en tenen:

```bash
docker compose exec -T bd psql -U ribera -d ribera -c "UPDATE centre
   SET latitud = 39.274361, longitud = -0.384833, precisio_punt = 'manual'
 WHERE id = (SELECT registre_id FROM identitat_importacio
              WHERE tipus_registre = 'centre' AND codi_origen = 'CEN19');"
```

Per corregir un altre punt, seguiu els mateixos passos: latitud i longitud sempre juntes,
en graus decimals (Oest i Sud en negatiu) i mai (0,0).

Per parar el servidor conservant les dades: `docker compose down`.

**Atenció:** `docker compose down -v` elimina també el volum de PostgreSQL i totes les dades persistides. Utilitzeu-lo només per començar de zero.

### 2. App Flutter

Cal tindre Flutter instal·lat i Chrome disponible per a la versió web, o l’SDK d’Android i un emulador per a Android. El `pubspec.lock` actual indica Flutter >= 3.44.0 i Dart >= 3.13.0 (< 4.0.0).

Tres pestanyes (Centres és la primera en obrir l'app). Totes segueixen el mateix patró: **la barra
de cerca i el botó d'accessibilitat (♿) sempre al mateix lloc, a dalt a la dreta**.

- **Centres**: mapa d’OpenStreetMap a pantalla completa, sense barra superior, com en una app de mapes.
  - A dalt flota la barra de cerca per triar el servei (amb una «x» per llevar el filtre; el filtre
    el fa l'API) i, davall, el botó «N centres sense ubicació», que obri els que no tenen punt.
  - A baix, centrada, la píldora «Veure la llista». En la llista, la barra queda fixa a dalt i la
    píldora canvia a «Veure el mapa».
  - En tocar un punt ix una targeta inferior amb el nom, el tipus, l'adreça i «Veure la fitxa».
  - Botons `+` i `−` i el crèdit «© OpenStreetMap». Si el mapa base no carrega, ho avisa i la
    resta funciona igual.
- **Serveis**: l'assistent «Kevin» pregunta per a qui és l'ajuda, en quin municipi i quin tipus de
  lloc, amb una barra de progrés de tres passos. Cada resposta filtra a l'API. Els botons queden
  fixos a baix: tornar arrere (sense perdre les respostes), «Qualsevol» i «Veure els N serveis».
- **Entitats**: la mateixa barra de cerca, per nom, i la llista d'entitats amb la forma jurídica i
  el municipi.

**Fitxes** de centre, servei i entitat: nom gran, etiqueta de tipus i adreça; botons grans de
**Trucar**, **Correu** i **Com arribar** (només si hi ha telèfon, correu o punt al mapa); i les
seccions (contactes, horaris, serveis, qui el gestiona...) en targetes.

**Accessibilitat** (botó ♿): obri una fulla amb
- **Alt contrast**: fons blanc, text negre i vores gruixudes. Funciona.
- **Mida de la lletra** i **Idioma**: es mostren desactivats amb l'etiqueta «Properament»; encara
  no estan implementats. (L'idioma es pot triar en arrancar amb `--dart-define=IDIOMA=es`.)

Sistema de disseny (a `app/lib/ui/theme/tema.dart` i `app/lib/ui/widgets/common/`): verd fosc per
a les accions, verd Ribera per a les icones; tres formes (píldora per a barres i botons, targeta
amb cantons de 16 per al contingut, cercle per als botons d'icona); botons d'almenys 48 px; espais
en múltiples de 8. Peces comunes: `BarraBusqueda`, `BotonAccesibilidad`, `PildoraFlotante`,
`TarjetaLista`, `TituloLista`, `AccionesFicha`, `Seccion`. La proposta visual completa és al
mockup de l'equip («Connectant la Ribera · Proposta d'interfície»).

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

El repositori ja inclou les plataformes web (`app/web/`) i Android (`app/android/`),
per tant no cal executar `flutter create` per a afegir Android.

Per executar en Android cal tindre l’SDK i un emulador configurats. Consulteu l’identificador amb `flutter devices` i substituïu `<id-emulador>` pel valor corresponent. Si Android bloqueja les peticions HTTP locals, cal permetre-les en la configuració de desenvolupament de l’aplicació.

#### Mòbil físic

En un mòbil de veritat `10.0.2.2` i `localhost` no apunten a l'ordinador: cal la IP de
l'ordinador a la xarxa local.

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

Usuaris de prova (es creen sols amb Docker): `admin@ribera.local` / `admin1234`, i
`ajuntament@`, `entitat@` i `persona@ribera.local` / `ribera1234`. També es crea un centre de
prova («Centre de proves (placeholder)», a Sueca) i tres vacants de prova. Si la base de dades ja
existia, apliqueu abans les taules noves:

```bash
docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/02-usuaris.sql
docker compose exec bd psql -U ribera -d ribera -f /docker-entrypoint-initdb.d/03-vacants-i-activacio.sql
```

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

Errors en JSON `{"error": "..."}`: **400** paràmetre no vàlid, **404** no existeix, **503** la base
de dades no respon, **500** error inesperat (sense detalls interns). Una llista buida és un **200** amb `[]`.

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

Variables d'entorn: `BD_URL`, `BD_USUARI`, `BD_CONTRASENYA` (obligatòries: sense elles l'API no
arranca), `SERVER_PORT` (per defecte 8080) i `CORS_ORIGENS` (per defecte `*`).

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

- **Java:** recomptes de `manifest.json`, els conjunts de `comprovacions.json`
  demanats a l'API (filtres combinats), segona càrrega sense duplicats, correcció que no
  s'esborra, codi erroni amb el camí i rollback, errors 400/404/405 en JSON, 503 quan la BD
  no respon, `/api/salut` i la documentació OpenAPI.
- **Flutter:** JSON → entitats (`conversores_test.dart`) i el repositori amb un client HTTP fals
  (`repositorios_test.dart`).

## Reorganización del cliente Flutter

Consulta [la guía de modularidad y verificación manual](docs/FLUTTER-MODULAR.md) para conocer
las responsabilidades de cada capa y ejecutar la interfaz en valenciano o castellano.

## Actualización del esquema (horarios y fuentes)

La base de dades incorpora els canvis següents:

- Els horaris de servei passen a dependre de la prestació concreta: `horari.prestacio_id`
  referencia `prestacio(id)` en lloc de `servei(id)`. Es mantenen els horaris de centres
  i entitats. L’API continua retornant els horaris en la fitxa del servei, sense canviar
  el contracte JSON utilitzat per Flutter.
- S’elimina la taula `font` i les seues 11 columnes de referència. Es conserven les fonts
  documentals en `dades/` i les taules `font_importacio` i `identitat_importacio`.
- S’adapten les cinc associacions d’horaris de servei i s’incorporen dues prestacions
  per a SASEM (`SER04–ENT01`) i Punt de Trobada Familiar (`SER05–ENT02`). La segona
  associació és institucional i no confirma el prestador directe.

Consulta [la guia d’actualització](docs/ACTUALIZACION-BD.md) i el script
[`bd/migraciones/02-horarios-prestaciones.sql`](bd/migraciones/02-horarios-prestaciones.sql)
per a instal·lacions existents. Les instal·lacions noves utilitzen directament
[`bd/01-esquema.sql`](bd/01-esquema.sql) i no necessiten la migració manual.

#### Comprovacions de la instal·lació

Amb les dades inicials, els recomptes esperats són:

| Taules | Entitats | Centres | Serveis | Prestacions | Horaris |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 16 | 19 | 21 | 29 | 21 | 19 |

Per a comprovar els recomptes i repetir la importació (des de l’arrel del repositori):

```bash
docker compose exec -T bd psql -U ribera -d ribera -c "SELECT
    (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE') AS taules,
    (SELECT COUNT(*) FROM entitat) AS entitats,
    (SELECT COUNT(*) FROM centre) AS centres,
    (SELECT COUNT(*) FROM servei) AS serveis,
    (SELECT COUNT(*) FROM prestacio) AS prestacions,
    (SELECT COUNT(*) FROM horari) AS horaris;"
docker compose run --rm importador
```

La segona importació de les mateixes dades no ha de crear registres nous ni alterar
els recomptes. Si heu usat `-p` per a la instal·lació, mantingueu el mateix nom de
projecte en totes les ordres.

La instal·lació neta, l’API, Flutter abans del redisseny visual i la reimportació
s’han comprovat amb Docker. Queda pendent verificar Flutter amb els últims canvis
visuals integrats. Els diagrames PNG històrics es conserven; el model Mermaid de
[`docs/MODEL-DADES.md`](docs/MODEL-DADES.md) reflecteix l’esquema actualitzat.
