plugins {
    java
    application
    id("org.springframework.boot") version "4.2.0"
}

repositories {
    mavenCentral()
}

dependencies {
    // La BOM de Spring Boot fixa les versions: per això la majoria de dependències no en porten
    implementation(platform("org.springframework.boot:spring-boot-dependencies:4.2.0"))
    implementation("org.springframework.boot:spring-boot-starter-webmvc")   // controladors REST + Jackson
    implementation("org.springframework.boot:spring-boot-starter-jdbc")     // DataSource (HikariCP)
    implementation("org.springframework.boot:spring-boot-starter-security")  // rutes protegides per rol, BCrypt
    implementation("org.springframework.boot:spring-boot-starter-oauth2-resource-server") // tokens JWT
    implementation("org.springdoc:springdoc-openapi-starter-webmvc-ui:3.2.1") // /v3/api-docs i Swagger UI
    runtimeOnly("org.postgresql:postgresql")

    testImplementation("org.springframework.boot:spring-boot-starter-test")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

application {
    mainClass = "ribera.Aplicacio"
}

tasks.bootJar {
    // Un sol fitxer amb el nom fix que fa servir el Dockerfile
    archiveFileName = "api.jar"
}

tasks.jar {
    enabled = false   // no cal el jar «plain»: només el de Spring Boot
}

tasks.withType<JavaCompile> {
    options.release = 21   // Java 21, com la imatge de Docker
    options.encoding = "UTF-8"
    options.compilerArgs.add("-parameters")
}

tasks.test {
    useJUnitPlatform()
    // Les proves llegeixen ../bd i ../dades des de la carpeta api/
    workingDir = rootProject.projectDir
    systemProperty("file.encoding", "UTF-8")
    testLogging {
        events("passed", "skipped", "failed")
    }
}
