# Tauler del Sprint 1 · Connectant la Ribera

**Objectiu:** integrar les dades del sprint en PostgreSQL, servir-les amb una API per capes
i consultar-les des de l'app Flutter (directori, assistent, fitxes i mapa).

Aquesta llista és la base per al tauler de GitHub Projects: cada fila és una targeta.
Ompliu la columna **Responsable** amb qui ho ha fet i enllaceu l'issue o el commit.

| # | Tasca | Àrea | Estat | Responsable | Evidència |
| --- | --- | --- | --- | --- | --- |
| 1 | Disseny E/R conceptual i cardinalitats | BD | Fet | | issue #2 · `docs/MODEL-DADES.md` |
| 2 | Creació de taules (`bd/01-esquema.sql`) | BD | Fet | | issue #3 |
| 3 | Importador de consola: lectors CSV, XML i JSON | Importació | Fet | | issue #4 · `importador/Lector*.java` |
| 4 | Importador repetible (insert o update per codi) i camí de l'error | Importació | Fet | | `ImportadorTest` |
| 5 | Punts dels centres documentats (`dades/complements`) | Dades | Fet | | `LLEGEIX-ME.md` dels complements |
| 6 | API: model, repositoris, serveis i controladors | API | Fet | | `api/app/src/main/java/ribera/` |
| 7 | API: filtres combinats al servidor | API | Fet | | `ApiTest` (comprovacions.json) |
| 8 | API: errors 400, 404 i 503 en JSON | API | Fet | | `ErrorsHttp` · `CONTRACTE.md` |
| 9 | Docker Compose: bd, importador i api | Servidor | Fet | | `docker-compose.yml` |
| 10 | App: ServeiHttp i Repositori injectats | App | Fet | | `app/lib/data/` · `repositorios_test.dart` |
| 11 | App: pestanya Centres (mapa, llista, filtre per servei) | App | Fet | | `ui/screens/pantalla_centros.dart` |
| 12 | App: mapa sense cartografia i centres sense punt | App | Fet | | `ui/screens/pantalla_centros.dart` |
| 13 | App: assistent Kevin (filtres a l'API, continuar i enrere) | App | Fet | | `ui/widgets/asistente/panel_kevin.dart` |
| 14 | App: fitxes de centre, servei i entitat | App | Fet | | `ui/screens/ficha_*.dart` |
| 15 | App: navegació adaptable (barra inferior / rail) | App | Fet | | `main.dart` |
| 16 | Proves Java i Flutter | Qualitat | Fet | | `./gradlew :app:test` · `flutter test` |
| 17 | Documentació: GUIA, C4, UML, contracte | Docs | Fet | | `docs/` |
| 18 | Demostració en mòbil (emulador Android) | App | **Pendent** | | captura o vídeo |
| 19 | Memòria tècnica i guió de la defensa actualitzats | Docs | **Pendent** | | |
| 20 | Migració de l'API de Javalin a Spring Boot (mateix contracte JSON) | API | Fet | | `docs/SPRING.md` |
| 21 | Taula d'usuaris i rols (sense tocar les taules existents) | BD | Fet | | `bd/02-usuaris.sql` |
| 22 | API: login JWT, rutes d'administració protegides per rol i àmbit | API | Fet | | `docs/ADMINISTRACIO.md` · `AdminTest` |
| 23 | App: compte i pantalles d'administració protegides per rol | App | Fet | | `lib/ui/sesion` · `lib/ui/screens/admin` |
| 24 | Activar/desactivar centres, serveis, entitats i vacants | API · App | Fet | | `bd/03-vacants-i-activacio.sql` |
| 25 | Vacants d'ocupació: publicació (ajuntament, entitat) i Kevin per a buscadors | API · App | Fet | | `docs/ADMINISTRACIO.md` |

## Canvis de prioritat del sprint

- **Simplificació i després arquitectura per capes.** Primer vam reduir el codi per poder
  explicar-lo; la correcció del sprint ens va demanar les capes vistes a classe
  (controlador → servei → repositori → entitats i repositori a l'app). Vam prioritzar-ho
  per davant de noves funcionalitats.
- **Filtres al servidor.** L'assistent filtrava a l'app; ho vam passar a l'API perquè
  «salut mental greu + Cullera» donava resultats incorrectes.
