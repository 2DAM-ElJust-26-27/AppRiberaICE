package ribera.servei;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

/**
 * Límit d'intents de login: després de 5 fallades seguides amb el mateix correu des de la mateixa IP,
 * cal esperar 5 minuts. Es compta per correu i IP perquè ningú puga bloquejar el compte d'un altre.
 * Es guarda en memòria: en reiniciar l'API, el compte torna a zero.
 */
@Component
public class LimitIntents {

    static final int MAXIM = 5;
    static final Duration ESPERA = Duration.ofMinutes(5);
    private static final int NETEJA_A_PARTIR_DE = 10_000;

    /** Intents comptats i quan es va fer l'últim. */
    private record Intents(int quants, Instant ultim) {
        boolean caducat(Instant ara) {
            return !ara.isBefore(ultim.plus(ESPERA));
        }
    }

    private final Map<String, Intents> perClau = new HashMap<>();
    private final Clock rellotge;

    @Autowired
    public LimitIntents() {
        this(Clock.systemUTC());
    }

    LimitIntents(Clock rellotge) {
        this.rellotge = rellotge;
    }

    /**
     * Compta un intent abans de comprovar la contrasenya (així moltes peticions alhora tampoc
     * passen del límit). Si ja no en queden, llança MassaIntentsException.
     */
    synchronized void compta(String correu, String ip) {
        Instant ara = rellotge.instant();
        if (perClau.size() >= NETEJA_A_PARTIR_DE) {
            perClau.values().removeIf(i -> i.caducat(ara));
        }
        String clau = clau(correu, ip);
        Intents abans = perClau.get(clau);
        if (abans == null || abans.caducat(ara)) {
            perClau.put(clau, new Intents(1, ara));
        } else if (abans.quants() >= MAXIM) {
            long queden = Duration.between(ara, abans.ultim().plus(ESPERA)).toMillis();
            throw new MassaIntentsException((queden + 999) / 1000);
        } else {
            perClau.put(clau, new Intents(abans.quants() + 1, ara));
        }
    }

    /** Contrasenya correcta (o error de la BD): el compte torna a zero. */
    synchronized void oblida(String correu, String ip) {
        perClau.remove(clau(correu, ip));
    }

    private static String clau(String correu, String ip) {
        return ip + " " + correu.toLowerCase(Locale.ROOT);
    }
}
