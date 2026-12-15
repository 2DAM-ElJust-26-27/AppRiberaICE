// Connectant la Ribera · API (Spring Boot)
// El connector de Spring Boot es baixa de Maven Central, com la resta de dependències.
pluginManagement {
    repositories {
        mavenCentral()
        gradlePluginPortal()
    }
}

rootProject.name = "ribera-api"
include("app")
