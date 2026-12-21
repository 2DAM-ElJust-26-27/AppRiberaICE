# Context de construcció: l'arrel del repositori (vegeu docker-compose.yml),
# perquè la imatge necessita tant api/ com app/.

# --- 1. App Flutter per a web ---
FROM debian:bookworm-slim AS web
RUN apt-get update \
    && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
    && rm -rf /var/lib/apt/lists/*
# Flutter estable (el pubspec.lock demana Flutter >= 3.44)
RUN git clone --depth 1 --branch stable https://github.com/flutter/flutter.git /flutter
ENV PATH="/flutter/bin:/flutter/bin/cache/dart-sdk/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web
WORKDIR /app
# Primer només les dependències (capa en memòria cau)
COPY app/pubspec.yaml app/pubspec.lock ./
RUN flutter pub get
COPY app/ ./
# Sense API_URL: en web, l'app crida l'API del mateix domini on s'ha obert
RUN flutter build web --release

# --- 2. Compilació de l'API (Gradle Wrapper + JDK 21) ---
FROM eclipse-temurin:21-jdk AS compilacio
WORKDIR /api
# Primer només els fitxers de Gradle: així Docker guarda les dependències en una capa
# i no les torna a baixar si només canvia el codi
COPY api/gradlew api/settings.gradle.kts ./
COPY api/gradle ./gradle
COPY api/app/build.gradle.kts ./app/
# Si el repositori s'ha clonat a Windows, gradlew pot tindre finals de línia CRLF
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew && ./gradlew --no-daemon -q :app:dependencies > /dev/null
COPY api/app/src ./app/src
# La web compilada va a la carpeta pública de Spring: es veu a l'arrel del domini (/)
COPY --from=web /app/build/web ./app/src/main/resources/static/
RUN ./gradlew --no-daemon -q :app:bootJar

# --- 3. Execució ---
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=compilacio /api/app/build/libs/api.jar api.jar
EXPOSE 8080
ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-jar", "api.jar"]
