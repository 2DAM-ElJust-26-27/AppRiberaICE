package ribera;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Punt d'entrada de l'API. Spring Boot busca els components d'aquest paquet i dels de baix
 * (@RestController, @Service, @Repository...), els crea i els injecta pel constructor:
 *
 *   controlador (HTTP) → servei (lògica + connexió) → repositori (SQL) → model (records)
 *
 * Les dades les carrega abans l'importador (ribera.importador.Importador), que és un altre programa.
 */
@SpringBootApplication
public class Aplicacio {

    public static void main(String[] args) {
        SpringApplication.run(Aplicacio.class, args);
    }
}
