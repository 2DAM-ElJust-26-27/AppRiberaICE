# Migració de l'API a Spring Boot

L'API de Connectant la Ribera passa de **Javalin** a **Spring Boot 4.2**, seguint els apunts
d'AD · U3 (Spring Framework i Spring Boot). Hem canviat el framework, però no el que veu l'app:

- **Mateixes rutes, mateixos paràmetres i mateix JSON.** Abans de migrar vam guardar les
  respostes de l'API de Javalin a 14 peticions (llistes, filtres, fitxes i errors) i, després,
  les de Spring: són idèntiques byte a byte. L'app Flutter no s'ha tocat.
- **Mateix SQL.** Els repositoris continuen amb JDBC (`PreparedStatement` i `ResultSet`).
  No fem servir JPA.
- **Mateix importador**, que continua sent una aplicació de consola dins del mateix jar.

Documents relacionats: [guia](GUIA.md) · [arquitectura](ARQUITECTURA.md) · [contracte](CONTRACTE.md).

## Què canvia, peça per peça

| Abans (Javalin) | Ara (Spring Boot) |
| --- | --- |
| Maven (`pom.xml`, `mvn package`) | Gradle Kotlin DSL amb wrapper (`settings.gradle.kts`, `app/build.gradle.kts`, `./gradlew`) |
| `Aplicacio.crea(bd)` creava tots els objectes a mà | `@SpringBootApplication`: Spring busca els components i els injecta pel constructor |
| `app.get("/api/centres", ...)` dins de `registra(Javalin)` | `@RestController` + `@GetMapping` |
| `Parametres.opcional(ctx, "municipi")` | `@RequestParam(name = "municipi", required = false) Long municipi` |
| `Parametres.id(ctx)` | `@PathVariable("id") long id` |
| `ctx.json(objecte)` | el mètode torna l'objecte i Spring (Jackson) el convertix en JSON |
| `BaseDades` (url, usuari i contrasenya; `DriverManager`) | `DataSource` de Spring (pool HikariCP) configurat a `application.properties` |
| El repositori obria i tancava la connexió | El **servei** obri la connexió del pool i la passa al repositori |
| `GestorErrors.registra(app)` | `ErrorsHttp` amb `@RestControllerAdvice` i `@ExceptionHandler` |
| Error de BD → **500** | Error de BD → **503**; 500 només per a errors inesperats |
| `enableCors(anyHost)` | `CorsConfig` (`WebMvcConfigurer`) amb els orígens de `CORS_ORIGENS` |
| — | `GET /api/salut`, `/v3/api-docs` i `/swagger-ui.html` (springdoc) |
| `java -cp api.jar ribera.importador.Importador` | `java -Dloader.main=ribera.importador.Importador -cp api.jar org.springframework.boot.loader.launch.PropertiesLauncher` |
| `ApiTest` arrancava Javalin al port 0 | `@SpringBootTest(webEnvironment = RANDOM_PORT)` |

## Projecte Gradle

```
api/
├── settings.gradle.kts          → nom del projecte i subprojecte app
├── gradlew · gradlew.bat        → Gradle Wrapper (baixa Gradle 9.7.1 la primera vegada)
├── gradle/wrapper/
├── variables_entorn.example     → variables per a treballar sense Docker
├── Dockerfile
└── app/
    ├── build.gradle.kts         → connectors i dependències
    └── src/
        ├── main/java/ribera/    → codi (vegeu les capes)
        ├── main/resources/application.properties
        └── test/java/ribera/    → proves
```

Dependències (`app/build.gradle.kts`). La BOM de Spring Boot fixa les versions, per això la
majoria no en porten:

| Dependència | Per a què |
| --- | --- |
| `spring-boot-dependencies:4.2.0` (`platform`) | versions compatibles entre si |
| `spring-boot-starter-webmvc` | servidor web, controladors REST i Jackson |
| `spring-boot-starter-jdbc` | `DataSource` amb el pool HikariCP |
| `springdoc-openapi-starter-webmvc-ui:3.2.1` | documentació OpenAPI i Swagger UI |
| `org.postgresql:postgresql` (`runtimeOnly`) | controlador JDBC de PostgreSQL |
| `spring-boot-starter-test` (`testImplementation`) | JUnit 5 i `@SpringBootTest` |

Ordres habituals (des de `api/`; a Windows, `.\gradlew.bat`):

| Ordre | Fa |
| --- | --- |
| `./gradlew :app:bootRun` | arranca l'API |
| `./gradlew :app:bootJar` | genera `app/build/libs/api.jar` |
| `./gradlew :app:test` | executa les proves |

## Configuració

`app/src/main/resources/application.properties` llig les variables d'entorn. Les de la base de
dades no tenen valor per defecte: si falten, l'API no arranca (així no ens connectem sense voler
a una BD equivocada).

| Propietat | Variable | Per defecte |
| --- | --- | --- |
| `spring.datasource.url` | `BD_URL` | — (obligatòria) |
| `spring.datasource.username` | `BD_USUARI` | — (obligatòria) |
| `spring.datasource.password` | `BD_CONTRASENYA` | — (obligatòria) |
| `spring.datasource.hikari.connection-timeout` | `BD_TEMPS_ESPERA_MS` | 5000 ms |
| `server.port` | `SERVER_PORT` | 8080 |
| `ribera.cors.origens` | `CORS_ORIGENS` | `*` |
| `spring.jackson.default-property-inclusion` | — | `non_null` (els camps null no s'envien, com abans) |

Hem mantingut els noms `BD_URL`, `BD_USUARI` i `BD_CONTRASENYA` que ja feien servir Docker i
l'importador, i el port 8080 que espera l'app.

## Les capes amb Spring

```
@RestController  →  @Service  →  @Repository  →  PostgreSQL
                       ↑ DataSource (pool)    ↘ model (records)
```

**Controlador.** Només HTTP: llig la ruta i els paràmetres i torna l'objecte.

```java
@RestController
@RequestMapping("/api/centres")
public class CentreControlador {

    private final CentreServei servei;

    public CentreControlador(CentreServei servei) {   // injecció pel constructor
        this.servei = servei;
    }

    @GetMapping("/{id}")
    public Centre fitxa(@PathVariable("id") long id) throws SQLException {
        return servei.fitxa(id);
    }
}
```

**Servei.** Valida, demana una connexió al `DataSource` i la torna al pool en acabar
(`try-with-resources`). Una fitxa fa diverses consultes amb la mateixa connexió.

```java
public Centre fitxa(long id) throws SQLException {
    Validacio.id(id);
    try (Connection connexio = dades.getConnection()) {
        Centre centre = centres.perId(connexio, id);
        if (centre == null) {
            throw new NoTrobatException("No existeix cap centre amb l'id " + id);
        }
        return centre.ambDetall(fills.contactes(connexio, CENTRE, id),
                fills.horaris(connexio, CENTRE, id), centres.serveis(connexio, id));
    }
}
```

**Repositori.** Rep la connexió i fa l'SQL. Tanca la sentència i el `ResultSet`, però no la
connexió, que és del servei. Les ajudes comunes són a `Jdbc` (abans `BaseDades`).

```java
public Centre perId(Connection c, long id) throws SQLException {
    return Jdbc.una(c, SELECT_CENTRE + " WHERE c.id = ?", CentreRepositori::centre, id);
}
```

Cap classe fa `new` d'una altra capa: Spring crea un objecte de cada `@RestController`,
`@Service` i `@Repository` i els passa pel constructor.

## Errors

`ErrorsHttp` (`@RestControllerAdvice`) convertix cada excepció en una resposta JSON
`{"error": "..."}`:

| Excepció | Codi |
| --- | --- |
| `ParametreInvalidException` (id negatiu) | 400 |
| `MethodArgumentTypeMismatchException` (`/api/centres/abc`, `?municipi=Cullera`) | 400 |
| `NoTrobatException` | 404 |
| `NoResourceFoundException` (ruta que no existeix) | 404 |
| `HttpRequestMethodNotSupportedException` (mètode que la ruta no té) | 405 |
| `SQLException`, `DataAccessException` (la BD no respon) | 503 |
| qualsevol altra | 500 |

En els errors 503 i 500, el detall s'escriu al registre del servidor i la resposta no ensenya
res intern (ni l'adreça de la BD ni l'SQL). Una llista buida continua sent un 200 amb `[]`.

## Salut, CORS i OpenAPI

- `GET /api/salut` fa un `SELECT 1`: `{"estat":"correcte"}` o un 503 si la BD no respon.
- **CORS:** `CorsConfig` permet `GET` a `/api/**` des dels orígens de `CORS_ORIGENS`.
  Per defecte `*`, perquè l'API és pública i de només lectura, i Flutter web canvia de port
  a cada `flutter run`. En producció es pot posar l'origen exacte de l'app.
- **OpenAPI:** springdoc genera la descripció a partir dels controladors i dels records del
  model. Les anotacions `@Tag`, `@Operation` i `@Parameter` hi afigen les explicacions.
  - `http://localhost:8080/v3/api-docs` → JSON OpenAPI 3
  - `http://localhost:8080/swagger-ui.html` → pàgina per a provar les rutes

## Importador

L'importador continua sent un programa de consola amb el seu `main`, dins de `api.jar`.
No arranca Spring: obri una connexió JDBC amb les mateixes variables `BD_*`.

El jar de Spring Boot guarda les classes en `BOOT-INF/`, per això ja no es pot executar amb
`java -cp api.jar ribera.importador.Importador`. El `PropertiesLauncher` de Spring Boot permet
triar una altra classe principal:

```bash
java -Dloader.main=ribera.importador.Importador -cp api.jar \
     org.springframework.boot.loader.launch.PropertiesLauncher /dades/sprint-1 /dades/complements
```

És l'`entrypoint` del servei `importador` a `docker-compose.yml`. L'únic canvi al codi de
l'importador és que `LectorJson` fa servir Jackson 3 (`tools.jackson.databind`), la versió que
porta Spring Boot 4.

## Docker

El `Dockerfile` compila amb el wrapper en una imatge `eclipse-temurin:21-jdk` i executa el
jar en `eclipse-temurin:21-jre`. Primer copia només els fitxers de Gradle i baixa les
dependències, perquè Docker les guarde en una capa i no les torne a baixar si només canvia el
codi. També convertix `gradlew` a finals de línia LF per si el repositori s'ha clonat a Windows
(`api/.gitattributes` ho evita als clons nous).

L'ordre per a arrancar-ho tot no canvia:

```bash
docker compose up -d --build
```

## Proves

| Prova | Què comprova | Necessita BD |
| --- | --- | --- |
| `LectorCsvTest` | lector CSV | no |
| `ApiSenseBdTest` | amb una BD que no existeix: 503 en JSON sense detalls; 400 i 404 abans d'anar a la BD | no |
| `ImportadorTest` | recomptes, segona càrrega sense duplicats, rollback... | sí |
| `ApiTest` | `@SpringBootTest` en un port lliure: `comprovacions.json`, 400, 404, 405, `/api/salut`, OpenAPI | sí |

`ApiTest` prepara la BD de proves abans que Spring arranque i li diu a Spring que s'hi
connecte amb `@DynamicPropertySource`. Si no hi ha `BD_PROVES_URL`, `ApiTest` no s'executa
(`@EnabledIfEnvironmentVariable`) i `ImportadorTest` s'omet.

```bash
cd api
BD_PROVES_URL=jdbc:postgresql://localhost:15432/ribera_proves ./gradlew :app:test
```

Resultat: 28 proves correctes (abans eren 24 amb Javalin).

## Com comprovar la migració a mà

Amb `docker compose up -d --build` en marxa:

```bash
curl -i http://localhost:8080/api/salut
curl -i http://localhost:8080/api/centres
curl -i "http://localhost:8080/api/serveis?municipi=40"
curl -i http://localhost:8080/api/serveis/12
curl -i http://localhost:8080/api/centres/abc        # 400
curl -i http://localhost:8080/api/centres/999999     # 404
curl -i http://localhost:8080/api/res                # 404
curl -i -X POST http://localhost:8080/api/centres    # 405
docker compose stop bd && curl -i http://localhost:8080/api/centres   # 503
docker compose start bd
```

I l'app Flutter, sense cap canvi: `cd app && flutter run -d chrome`.

## Evolució

Ja feta: administració amb Spring Security i tokens JWT (vegeu [ADMINISTRACIO.md](ADMINISTRACIO.md)).

## Evolució (abans d'afegir l'administració)

L'API només consulta dades públiques, per això no té autenticació. Quan hi haja part
d'administració (crear o modificar centres), el pas següent seria afegir Spring Security per
a protegir les rutes d'escriptura i validar els cossos de les peticions amb Bean Validation
(`@Valid`, `@NotBlank`...).
