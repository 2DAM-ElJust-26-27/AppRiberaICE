# AppRiberaICE · Cliente Flutter modular

## Decisiones adoptadas

- A1: StatefulWidget, setState y FutureBuilder. El estado permanece en la pantalla.
- B2: un conversor JSON por entidad; el dominio no conoce el JSON.
- C2: contratos de repositorio en domain; implementaciones REST en data.
- D3: textos de interfaz centralizados en valenciano (por defecto) y castellano.
- E1: inyección por constructor, sin gestor de dependencias externo.
- F1: comprobación manual. Se conservan y adaptan las siete pruebas Flutter originales, sin crear una nueva batería.

La API Java, Docker, SQL y datos originales quedan intactos. Las rutas, parámetros y claves JSON mantienen su nomenclatura original. Los nombres, descripciones y mensajes de error enviados por el servidor no se traducen. Se añade únicamente flutter_localizations, del SDK de Flutter, para la localización nativa de Material.

## Mapa de responsabilidades

```text
lib/config/configuracion_api.dart
lib/config/configuracion_idioma.dart
lib/data/errors/error_api.dart
lib/data/mappers/conversor_centro.dart
lib/data/mappers/conversor_contacto.dart
lib/data/mappers/conversor_entidad.dart
lib/data/mappers/conversor_horario.dart
lib/data/mappers/conversor_json.dart
lib/data/mappers/conversor_prestacion.dart
lib/data/mappers/conversor_referencia.dart
lib/data/mappers/conversor_servicio.dart
lib/data/repositories/repositorio_centros_api.dart
lib/data/repositories/repositorio_entidades_api.dart
lib/data/repositories/repositorio_servicios_api.dart
lib/data/services/servicio_http.dart
lib/domain/entities/centro.dart
lib/domain/entities/contacto.dart
lib/domain/entities/entidad.dart
lib/domain/entities/horario.dart
lib/domain/entities/prestacion.dart
lib/domain/entities/referencia.dart
lib/domain/entities/servicio.dart
lib/domain/errors/error_repositorio.dart
lib/domain/logic/logica_asistente.dart
lib/domain/repositories/repositorio_centros.dart
lib/domain/repositories/repositorio_entidades.dart
lib/domain/repositories/repositorio_servicios.dart
lib/main.dart
lib/ui/app.dart
lib/ui/l10n/textos.dart
lib/ui/l10n/textos_ca.dart
lib/ui/l10n/textos_es.dart
lib/ui/navigation/abrir_pantalla.dart
lib/ui/navigation/enlaces_contacto.dart
lib/ui/navigation/navegacion.dart
lib/ui/screens/ficha_centro.dart
lib/ui/screens/ficha_entidad.dart
lib/ui/screens/ficha_servicio.dart
lib/ui/screens/pantalla_asistente.dart
lib/ui/screens/pantalla_centros.dart
lib/ui/screens/pantalla_entidades.dart
lib/ui/screens/pantalla_inicio.dart
lib/ui/theme/colores.dart
lib/ui/theme/tema.dart
lib/ui/widgets/asistente/pregunta_asistente.dart
lib/ui/widgets/asistente/resultados_asistente.dart
lib/ui/widgets/asistente/resumen_respuestas.dart
lib/ui/widgets/asistente/saludo_asistente.dart
lib/ui/widgets/centros/aviso_mapa.dart
lib/ui/widgets/centros/centros_sin_ubicacion.dart
lib/ui/widgets/centros/fila_centro.dart
lib/ui/widgets/centros/filtro_centros.dart
lib/ui/widgets/centros/lista_centros.dart
lib/ui/widgets/centros/mapa_centros.dart
lib/ui/widgets/centros/tarjeta_centro.dart
lib/ui/widgets/common/carga_datos.dart
lib/ui/widgets/common/dato.dart
lib/ui/widgets/common/enlace.dart
lib/ui/widgets/common/indicador_carga.dart
lib/ui/widgets/common/lista_contactos.dart
lib/ui/widgets/common/lista_horarios.dart
lib/ui/widgets/common/mensaje_error.dart
lib/ui/widgets/common/navegacion_adaptativa.dart
lib/ui/widgets/common/seccion.dart
lib/ui/widgets/entidades/lista_entidades.dart
lib/ui/widgets/fichas/contenido_centro.dart
lib/ui/widgets/fichas/contenido_entidad.dart
lib/ui/widgets/fichas/contenido_servicio.dart
```

## Cadena de montaje: listado de centros

1. main.dart instancia ServicioHttp y los tres repositorios REST.
2. Navegacion monta las pantallas con sus interfaces y callbacks de navegación.
3. PantallaCentros solicita obtenerCentros() al contrato RepositorioCentros.
4. RepositorioCentrosApi ejecuta GET /api/centres mediante ServicioHttp.
5. ServicioHttp comprueba HTTP y decodifica JSON.
6. ConversorCentro construye Centro y delega referencias, contactos y horarios a sus conversores.
7. cargaDatos espera el Future y presenta carga, error o datos.
8. PantallaCentros entrega los objetos a MapaCentros o ListaCentros.
9. Al seleccionar un centro, el callback llega a Navegacion. FichaCentro carga los datos y ContenidoCentro los presenta.

Para añadir una fuente de datos, implementar el contrato correspondiente y sustituir la instancia en main.dart. Para añadir un idioma, incorporar su diccionario, registrar el Locale en textos.dart y permitirlo en la configuración de arranque. Para añadir una pestaña, crear su pantalla y registrar su destino en navegacion.dart y navegacion_adaptativa.dart. No se requiere modificar la capa HTTP si el contrato REST no cambia.

## Arranque

Desde la raíz del proyecto:

```bash
docker compose up -d --build
docker compose logs importador
cd app
flutter pub get
flutter analyze
flutter run -d chrome
```

Castellano:

```bash
flutter run -d chrome --dart-define=IDIOMA=es
```

API alternativa (por ejemplo, emulador Android):

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:8080 --dart-define=IDIOMA=es
```

El proyecto original solo incluye archivos de plataforma web. Si se desea otra plataforma, habrá que generarla/configurarla en el entorno local.

## Comprobación manual (pendiente de ejecución)

- [ ] Arranca la API y el cliente sin errores; flutter analyze no presenta errores de compilación.
- [ ] Se muestran tres pestañas; barra inferior en ancho menor de 840 y vertical derecha en escritorio.
- [ ] Cambiar de pestaña conserva el estado y las respuestas del asistente.
- [ ] Centros: mapa inicial, marcadores, tarjeta, ficha, lista y filtro por servicio.
- [ ] Centros sin ubicación: botón, hoja inferior, selección y ficha; también aparecen en lista.
- [ ] Si falla OpenStreetMap, aparece el aviso y se puede acceder a la lista y fichas.
- [ ] Kevin: tres preguntas, opción cualquiera, recuentos, retroceder, ver resultados antes de terminar, continuar y reiniciar.
- [ ] Listas vacías y resultados sin coincidencias se muestran correctamente.
- [ ] Fichas de centro, servicio y entidad: campos, contactos, horarios, prestaciones y enlaces cruzados.
- [ ] Teléfono, correo y web abren el manejador correspondiente.
- [ ] Sin API: se muestra el error de conexión, sin bloquear la aplicación.
- [ ] Arranque en castellano: textos propios traducidos y datos REST sin modificar.

También se pueden ejecutar las pruebas originales adaptadas con `flutter test` desde app/. No son un requisito de F1.

## Estado de verificación

El entorno de entrega no dispone de Flutter, Dart ni Docker. Se revisó estáticamente el código y se verificaron las referencias internas, las rutas y claves REST, las traducciones y la conservación de los archivos del servidor. No se ha compilado ni ejecutado la aplicación ni las pruebas: la lista anterior debe completarse en el entorno local. `flutter pub get` resolverá las versiones según el SDK instalado. Los PNG históricos del cliente se conservan; los diagramas Mermaid de ARQUITECTURA.md están actualizados.

## Referencias

- Código de AppRiberaICE-main(5).zip y contrato REST en CONTRACTE.md.
- PMDM1234.zip: orientación a objetos, HTTP, widgets, FutureBuilder y tematización.
- PMDM 567.zip: navegación 5.1/5.2/5.3, diseño adaptativo y UI avanzada.
- Temario de Flutter de la escuela: https://joamuran.net/flutter2027/.
