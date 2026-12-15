# Arquitectura · Connectant la Ribera

Model C4 en tres nivells (context, contenidors i components) i diagrames UML de classes.
Els diagrames són Mermaid: GitHub els dibuixa directament. Les imatges PNG de
[`diagrames/`](diagrames) són les originals, per a la memòria. Els PNG de components i UML de Flutter corresponen a la versió anterior; els Mermaid d’aquest document descriuen la nova arquitectura.

## C4 · Nivell 1: context

Qui usa el sistema i amb què es comunica.

```mermaid
flowchart LR
    usuari(["👤 Persona usuària<br/>ciutadania i familiars cuidadors"])
    sistema["Connectant la Ribera<br/><i>directori de serveis socials<br/>de la Ribera Alta i Baixa</i>"]
    osm["OpenStreetMap<br/><i>imatges del mapa base</i>"]
    fitxers[("Fitxers del Sprint 1<br/>XML · CSV · JSON")]

    usuari -- "consulta centres, serveis i entitats" --> sistema
    sistema -- "descarrega el mapa base (HTTPS)" --> osm
    fitxers -- "es carreguen una vegada o quan canvien" --> sistema
```

## C4 · Nivell 2: contenidors

Cada caixa és un programa que s'executa per separat. Els tres de baix són contenidors Docker.

```mermaid
flowchart TB
    usuari(["👤 Persona usuària"])
    app["<b>App Flutter</b><br/>web i mòbil<br/><i>Dart · setState · FutureBuilder</i>"]
    osm["OpenStreetMap"]

    subgraph docker ["Docker Compose"]
        api["<b>API</b> · ribera-api<br/><i>Java 21 · Spring Boot · JDBC</i><br/>port 8080, només GET"]
        imp["<b>Importador</b> · ribera-importador<br/><i>aplicació de consola Java</i><br/>s'executa i acaba"]
        bd[("<b>PostgreSQL 16</b> · ribera-bd<br/>port 15432 a l'ordinador")]
    end

    dades[("dades/sprint-1<br/>dades/complements")]

    usuari --> app
    app -- "HTTP + JSON<br/>/api/centres, /api/serveis..." --> api
    app -- "imatges del mapa" --> osm
    api -- "JDBC (SELECT)" --> bd
    imp -- "llig" --> dades
    imp -- "JDBC (INSERT/UPDATE)<br/>en una transacció" --> bd
```

L'importador i l'API són el mateix `api.jar`, però programes diferents: cadascun té el seu
`main` (`ribera.importador.Importador` i `ribera.Aplicacio`). L'importador es llança amb el
`PropertiesLauncher` de Spring Boot (`-Dloader.main=...`) i no arranca Spring. L'API arranca quan l'importador
ha acabat bé (`service_completed_successfully`).

## C4 · Nivell 3: components de l'API

Una petició travessa les capes sempre en el mateix sentit. Cap capa coneix la de dalt.

```mermaid
flowchart TB
    app["App Flutter"]
    subgraph api ["API (ribera)"]
        ctl["<b>controlador</b> · @RestController<br/>CentreControlador · ServeiControlador · EntitatControlador · SalutControlador<br/><i>@GetMapping; torna objectes i Spring fa el JSON</i>"]
        err["<b>ErrorsHttp</b> · @RestControllerAdvice<br/><i>excepció → 400 / 404 / 405 / 503 / 500 en JSON</i>"]
        srv["<b>servei</b> · @Service<br/>CentreServei · ServeiServei · EntitatServei · SalutServei<br/><i>valida, obri la connexió i junta dades; NoTrobat → 404</i>"]
        ds["<b>DataSource</b><br/><i>pool HikariCP configurat per Spring</i>"]
        rep["<b>repositori</b> · @Repository<br/>CentreRepositori · ServeiRepositori · EntitatRepositori · FillsRepositori<br/><i>rep la connexió; SQL amb paràmetres; ResultSet → entitat</i>"]
        mod["<b>model</b><br/>Centre · Servei · Entitat · Referencia · Filtre..."]
    end
    pg[("PostgreSQL")]

    app -- "GET /api/serveis?collectiu=5&municipi=12" --> ctl
    ctl --> srv --> rep --> pg
    srv -- "getConnection()" --> ds --> pg
    ctl -. "excepcions" .-> err
    rep -. "crea" .-> mod
```

## C4 · Nivell 3: components de l'importador

```mermaid
flowchart LR
    fitxers[("catalegs.csv · territori.csv<br/>entitats.xml · centres.json · serveis.json<br/>punts-centres.csv")]
    subgraph imp ["Importador (ribera.importador)"]
        lec["<b>Lectors</b><br/>LectorCsv · LectorXml · LectorJson<br/><i>parseig: fitxer → entitats del model</i>"]
        coo["<b>Importador</b><br/><i>coordinació: ordre, codi → id,<br/>camí de l'error, transacció</i>"]
        rep["<b>ImportacioRepositori</b><br/><i>SQL: insert o update<br/>per identitat_importacio</i>"]
    end
    pg[("PostgreSQL")]

    fitxers --> lec --> coo --> rep --> pg
```

Les entitats del model (`Centre`, `Servei`, `Entitat`...) són les mateixes que torna l'API.
Una `Referencia` porta el **codi** quan ve d'un fitxer (MUN47) i l'**id i el nom** quan ve de
la base de dades.

## C4 · Nivell 3: components de l'app

```mermaid
flowchart TB
    main["main.dart · inyección"]
    nav["ui/navigation · montaje de pantallas"]
    pan["ui/screens · setState y FutureBuilder"]
    widgets["ui/widgets · representación"]
    contratos["domain/repositories · interfaces"]
    rep["data/repositories · implementaciones REST"]
    http["data/services · ServicioHttp"]
    conv["data/mappers · conversores JSON"]
    mod["domain/entities · entidades"]
    api["API REST"]
    main --> nav --> pan --> widgets
    main --> rep
    pan --> contratos
    rep -. implementa .-> contratos
    rep --> http --> api
    rep --> conv --> mod
    widgets --> mod
```

## UML · classes de l'API

```mermaid
classDiagram
    direction LR
    class CentreControlador {
        <<RestController>>
        -CentreServei servei
        +llista(servei, collectiu, municipi, tipus) List~Centre~
        +fitxa(long id) Centre
    }
    class CentreServei {
        <<Service>>
        -DataSource dades
        -CentreRepositori centres
        -FillsRepositori fills
        +llista(Filtre f) List~Centre~
        +fitxa(long id) Centre
    }
    class CentreRepositori {
        <<Repository>>
        +tots(Connection c, Filtre f) List~Centre~
        +perId(Connection c, long id) Centre
        +serveis(Connection c, long centreId) List~Referencia~
    }
    class ServeiServei {
        +llista(Filtre f) List~Servei~
        +fitxa(long id) Servei
    }
    class ServeiRepositori {
        <<Repository>>
        +tots(Connection c, Filtre f) List~Servei~
        +perId(Connection c, long id) Servei
        +prestacions(Connection c, long id) List~Prestacio~
        +collectiusPerServei(Connection c) Map
    }
    class FillsRepositori {
        <<Repository>>
        +contactes(Connection c, Pare p, long id) List~Contacte~
        +horaris(Connection c, Pare p, long id) List~Horari~
        +horarisServei(Connection c, long id) List~Horari~
    }
    class Jdbc {
        +llista(Connection c, sql, Mapejador, params)$ List~T~
        +una(Connection c, sql, Mapejador, params)$ T
    }
    class ErrorsHttp {
        <<RestControllerAdvice>>
        +parametreInvalid() 400
        +noTrobat() 404
        +baseDades() 503
    }
    class Centre {
        <<record>>
        Long id
        String codi
        String nom
        Referencia tipus
        Referencia municipi
        Double latitud
        Double longitud
        List~Contacte~ contactes
        List~Referencia~ serveis
    }
    class Servei {
        <<record>>
        Long id
        String nom
        List~Referencia~ collectius
        List~Referencia~ municipis
        List~Prestacio~ prestacions
    }
    class Prestacio {
        <<record>>
        Referencia entitat
        List~Referencia~ centres
        List~Horari~ horaris
    }
    class Referencia {
        <<record>>
        Long id
        String codi
        String nom
    }
    class Filtre {
        <<record>>
        Long collectiuId
        Long municipiId
        Long tipusCentreId
        Long serveiId
    }

    CentreControlador --> CentreServei
    CentreServei --> CentreRepositori
    CentreServei --> FillsRepositori
    ServeiServei --> ServeiRepositori
    ServeiServei --> FillsRepositori
    CentreRepositori --> Jdbc
    ServeiRepositori --> Jdbc
    FillsRepositori --> Jdbc
    CentreRepositori ..> Centre : crea
    ServeiRepositori ..> Servei : crea
    Servei "1" *-- "0..*" Prestacio
    Centre --> Referencia
    Prestacio --> Referencia
```

`ServeiControlador`, `EntitatControlador`, `EntitatServei` i `EntitatRepositori` segueixen
el mateix esquema que els de centres.

## UML · classes de l'importador

```mermaid
classDiagram
    direction LR
    class Importador {
        -ImportacioRepositori repo
        -Map~String,Long~ municipis, entitats, centres
        +main(String[] args)$
        +importa()
        +resum() String
        -resol(mapa, Referencia, fitxer, cami) Long$
    }
    class LectorCsv {
        +catalegs(Path) List~Cataleg~$
        +territori(Path) List~Municipi~$
        +punts(Path) List~Centre~$
        +parseja(String) List~Map~$
    }
    class LectorXml {
        +entitats(Path) List~Entitat~$
    }
    class LectorJson {
        +centres(Path) List~Centre~$
        +serveis(Path) List~Servei~$
    }
    class ImportacioRepositori {
        +paquet(nom, versio)
        +idDelCodi(tipus, codi) Long
        +insereixCentre(...) long
        +actualitzaCentre(...)
        +prestacio(serveiId, entitatId) long
    }
    class ErrorImportacio
    Importador ..> LectorCsv
    Importador ..> LectorXml
    Importador ..> LectorJson
    Importador --> ImportacioRepositori
    Importador ..> ErrorImportacio : llança
```

## UML · classes de l'app

```mermaid
classDiagram
    class RepositorioCentros {
        <<interface>>
        +obtenerCentros()
        +obtenerCentro(id)
    }
    class RepositorioServicios {
        <<interface>>
        +obtenerServicios()
        +obtenerServicio(id)
    }
    class RepositorioEntidades {
        <<interface>>
        +obtenerEntidades()
        +obtenerEntidad(id)
    }
    RepositorioCentros <|.. RepositorioCentrosApi
    RepositorioServicios <|.. RepositorioServiciosApi
    RepositorioEntidades <|.. RepositorioEntidadesApi
    RepositorioCentrosApi --> ServicioHttp
    RepositorioServiciosApi --> ServicioHttp
    RepositorioEntidadesApi --> ServicioHttp
    RepositorioCentrosApi --> ConversorCentro
    RepositorioServiciosApi --> ConversorServicio
    RepositorioEntidadesApi --> ConversorEntidad
    ConversorCentro ..> Centro
    ConversorServicio ..> Servicio
    ConversorEntidad ..> Entidad
    PantallaCentros --> RepositorioCentros
    PantallaCentros --> RepositorioServicios
    PantallaAsistente --> RepositorioServicios
    PantallaEntidades --> RepositorioEntidades
    ServicioHttp ..> ErrorApi
```
