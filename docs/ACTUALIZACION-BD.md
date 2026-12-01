# Actualización de PostgreSQL: horarios y fuentes

## Cambios

- `horari.servei_id` pasa a `horari.prestacio_id`, FK a `prestacio(id)`.
  Los horarios de centros y entidades, sus ID y franjas se conservan.
- Se elimina la tabla `font` y sus 11 columnas de referencia. Se conservan
  `font_importacio`, `identitat_importacio` y los documentos originales de procedencia.
- Los cinco horarios de servicio se importan dentro de sus prestaciones. Las dos
  asociaciones añadidas por decisión del proyecto son SER04–ENT01 y SER05–ENT02.
  La segunda es una asociación institucional, no una confirmación del proveedor directo.
- La API reúne los horarios de las prestaciones en `horaris` de la ficha del servicio.
  Flutter conserva las rutas y estructura JSON anteriores. No se modifica `app/`.

## Instalación existente (incluida la que ya modificamos con DBeaver)

Copia los archivos actualizados sobre tu repositorio existente, conservando `.git` y `.env`.
Ejecuta desde su raíz, con la misma carpeta y el mismo nombre de proyecto Compose de siempre
(si usabas `-p`, mantén ese parámetro en todos los comandos).

```bash
docker compose ps -a
# Detenemos el servidor durante la actualización, no PostgreSQL.
docker compose stop api importador
docker compose up -d bd
# Si PostgreSQL está arrancando, comprueba su estado antes del siguiente paso.
docker compose exec bd pg_isready -U ribera -d ribera
# Copia de seguridad fuera del repositorio. Usa un nombre que no exista.
docker compose exec -T bd pg_dump -U ribera -d ribera -Fc > ../ribera_antes_actualizacion.dump
# Comprobar que pg_dump terminó correctamente y que el archivo es legible.
docker compose exec -T bd pg_restore -l < ../ribera_antes_actualizacion.dump
```

Si todo lo anterior ha sido correcto:

```bash
docker compose exec -T bd psql -U ribera -d ribera -v ON_ERROR_STOP=1 < bd/migraciones/02-horarios-prestaciones.sql
```

La migración es un único bloque atómico. Si ya se hicieron ambos cambios, no repite
la transformación de los ID. Si hay horarios ambiguos o `font` contiene datos, falla
sin aplicar la migración: hay que revisar el caso, no borrar los datos a la fuerza.

```bash
docker compose up -d --build
docker compose ps -a
docker compose logs --tail=50 importador api
```

El importador debe terminar con código 0 y la API quedar en ejecución. No ejecutar
`docker compose down -v`: destruiría la base de datos. El esquema `01-esquema.sql`
solo se aplica automáticamente sobre un volumen nuevo. La migración del subdirectorio
se ejecuta explícitamente con psql, no en la inicialización de una instalación nueva.

## Comprobaciones manuales

En DBeaver o psql:

```sql
SELECT codi_origen('servei', p.servei_id) AS servei,
       codi_origen('entitat', p.entitat_id) AS entitat,
       h.descripcio
FROM horari h JOIN prestacio p ON p.id = h.prestacio_id
ORDER BY 1;

SELECT count(*) FROM horari;   -- 19 con los datos iniciales
SELECT count(*) FROM prestacio; -- 21 con los datos iniciales
SELECT to_regclass('public.font'); -- NULL
```

Comprueba las cinco asociaciones: SER04–ENT01, SER05–ENT02, SER13–ENT13,
SER14–ENT01, SER30–ENT01. Los ID numéricos dependen de la instalación.

Prueba HTTP (los puertos son los predeterminados):

```bash
for ruta in centres serveis entitats; do
  curl -fsS "http://localhost:8080/api/$ruta" | python3 -m json.tool
done
# En esta instalación, SASEM tiene ID 4; si difiere, buscarlo en la lista de servicios.
curl -fsS http://localhost:8080/api/serveis/4 | python3 -m json.tool
cd app
flutter run -d chrome
```

En la ficha de SASEM debe aparecer DIARI, y en Punt de Trobada Familiar,
PUNTUAL PROGRAMADA. Comprueba también fichas de centro y entidad, filtros y mapa.

## Instalación limpia y pruebas existentes

El README explica cómo levantar otro proyecto Compose con otros puertos. En una
instalación limpia deben aparecer 16 tablas, 21 prestaciones y 19 horarios; repetir
la importación no debe duplicar los registros. Se han añadido comprobaciones a
`ImportadorTest` y `ApiTest`. Para ejecutarlas, sigue el apartado Proves del README
con una base separada `ribera_proves`: las pruebas borran su esquema público.
Nunca apuntes `BD_PROVES_URL` a `ribera`.

Los diagramas PNG históricos no se han regenerado; el Mermaid en MODEL-DADES.md
es el esquema actualizado. Los archivos de fuentes documentales se conservan.
