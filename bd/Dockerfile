# Imatge de la BD amb l'esquema i les dades dins.
# PostgreSQL executa aquests .sql (per ordre) només la primera vegada que es crea el volum.
# Es copien a la imatge perquè a Coolify els bind mounts relatius (./bd) arriben buits.
FROM postgres:16-alpine
COPY 0*.sql /docker-entrypoint-initdb.d/
