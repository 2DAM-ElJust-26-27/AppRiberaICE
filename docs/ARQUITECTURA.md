# Arquitectura · Connectant la Ribera

Model C4 en tres nivells (context, contenidors i components) i diagrames UML de classes.
Els diagrames són Mermaid: GitHub els dibuixa directament. Les imatges PNG de
[`diagrames/`](diagrames) són les mateixes, per a la memòria.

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
        api["<b>API</b> · ribera-api<br/><i>Java 21 · Javalin · JDBC</i><br/>port 8080, només GET"]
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
`main` (`ribera.importador.Importador` i `ribera.Aplicacio`). L'API arranca quan l'importador
ha acabat bé (`service_completed_successfully`).

## C4 · Nivell 3: components de l'API

Una petició travessa les capes sempre en el mateix sentit. Cap capa coneix la de dalt.

```mermaid
flowchart TB
    app["App Flutter"]
    subgraph api ["API (ribera)"]
        ctl["<b>controlador</b><br/>CentreControlador · ServeiControlador · EntitatControlador<br/><i>llig la petició, torna JSON i el codi HTTP</i>"]
        err["<b>GestorErrors</b><br/><i>excepció → 400 / 404 / 500 en JSON</i>"]
        srv["<b>servei</b><br/>CentreServei · ServeiServei · EntitatServei<br/><i>valida i junta dades; NoTrobat → 404</i>"]
        rep["<b>repositori</b><br/>CentreRepositori · ServeiRepositori · EntitatRepositori · FillsRepositori<br/><i>SQL amb paràmetres; ResultSet → entitat</i>"]
        bdc["<b>BaseDades</b><br/><i>obri i tanca connexió, sentència i ResultSet</i>"]
        mod["<b>model</b><br/>Centre · Servei · Entitat · Referencia · Filtre..."]
    end
    pg[("PostgreSQL")]

    app -- "GET /api/serveis?collectiu=5&municipi=12" --> ctl
    ctl --> srv --> rep --> bdc --> pg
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
    subgraph app ["App Flutter (lib/)"]
        main["<b>main.dart</b><br/><i>crea ServeiHttp i Repositori una vegada<br/>i els passa per constructor</i>"]
        pan["<b>pantalles/</b><br/>centres · assistent (Kevin) · entitats · fitxes<br/><i>setState + FutureBuilder</i>"]
        rep["<b>dades/repositori.dart</b><br/><i>JSON → Centre, Servei, Entitat</i>"]
        http["<b>dades/servei_http.dart</b><br/><i>GET, paràmetres i ErrorApi</i>"]
        mod["<b>models.dart</b>"]
    end
    api["API"]

    main -. "injecta" .-> pan
    pan --> rep --> http -- "HTTP" --> api
    rep -. "crea" .-> mod
```

## UML · classes de l'API

```mermaid
classDiagram
    direction LR
    class CentreControlador {
        -CentreServei servei
        +registra(Javalin app)
        -llista(Context ctx)
        -fitxa(Context ctx)
    }
    class CentreServei {
        -CentreRepositori centres
        -FillsRepositori fills
        +llista(Filtre f) List~Centre~
        +fitxa(long id) Centre
    }
    class CentreRepositori {
        -BaseDades bd
        +tots(Filtre f) List~Centre~
        +perId(long id) Centre
        +serveis(long centreId) List~Referencia~
    }
    class ServeiServei {
        +llista(Filtre f) List~Servei~
        +fitxa(long id) Servei
    }
    class ServeiRepositori {
        +tots(Filtre f) List~Servei~
        +perId(long id) Servei
        +prestacions(long id) List~Prestacio~
        +collectiusPerServei() Map
    }
    class FillsRepositori {
        +contactes(Pare p, long id) List~Contacte~
        +horaris(Pare p, long id) List~Horari~
    }
    class BaseDades {
        +connecta() Connection
        +llista(sql, Mapejador, params) List~T~
        +una(sql, Mapejador, params) T
    }
    class GestorErrors {
        +registra(Javalin app)$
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
    CentreRepositori --> BaseDades
    ServeiRepositori --> BaseDades
    FillsRepositori --> BaseDades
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
    direction LR
    class ServeiHttp {
        +String urlBase
        +Client client
        +get(ruta, parametres) Future
    }
    class ErrorApi {
        +int? codi
        +String missatge
    }
    class Repositori {
        -ServeiHttp _http
        +centres(servei, collectiu, municipi, tipus) Future~List~Centre~~
        +centre(id) Future~Centre~
        +serveis(collectiu, municipi, tipus) Future~List~Servei~~
        +servei(id) Future~Servei~
        +entitats() Future~List~Entitat~~
        +entitat(id) Future~Entitat~
    }
    class PantallaAssistent {
        -List~Referencia?~ _respostes
        -int _pas
        -_demana() Future
        -_respon(Referencia?)
        -_enrere()
    }
    class PantallaCentres {
        -bool _mapaBaseFalla
        -_triaServei(int?)
    }
    class Centre
    class Servei
    class Entitat
    Repositori --> ServeiHttp : injectat
    ServeiHttp ..> ErrorApi : llança
    PantallaAssistent --> Repositori : injectat
    PantallaCentres --> Repositori : injectat
    Repositori ..> Centre : crea
    Repositori ..> Servei : crea
    Repositori ..> Entitat : crea
```
