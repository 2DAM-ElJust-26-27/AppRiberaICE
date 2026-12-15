# --- Compilació (Gradle Wrapper + JDK 21) ---
FROM eclipse-temurin:21-jdk AS compilacio
WORKDIR /api
# Primer només els fitxers de Gradle: així Docker guarda les dependències en una capa
# i no les torna a baixar si només canvia el codi
COPY gradlew settings.gradle.kts ./
COPY gradle ./gradle
COPY app/build.gradle.kts ./app/
# Si el repositori s'ha clonat a Windows, gradlew pot tindre finals de línia CRLF
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew && ./gradlew --no-daemon -q :app:dependencies > /dev/null
COPY app/src ./app/src
RUN ./gradlew --no-daemon -q :app:bootJar

# --- Execució ---
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=compilacio /api/app/build/libs/api.jar api.jar
EXPOSE 8080
ENTRYPOINT ["java", "-Dfile.encoding=UTF-8", "-jar", "api.jar"]
