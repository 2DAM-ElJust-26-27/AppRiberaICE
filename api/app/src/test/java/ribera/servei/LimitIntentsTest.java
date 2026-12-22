package ribera.servei;

import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;

import static org.junit.jupiter.api.Assertions.*;

/** Límit d'intents de login, amb un rellotge que avança quan volem. */
class LimitIntentsTest {

    private static final String CORREU = "admin@ribera.local";
    private static final String IP = "203.0.113.7";

    private Instant ara = Instant.parse("2026-12-22T08:00:00Z");
    private final LimitIntents limit = new LimitIntents(new Clock() {
        @Override
        public ZoneId getZone() {
            return ZoneOffset.UTC;
        }

        @Override
        public Clock withZone(ZoneId zona) {
            return this;
        }

        @Override
        public Instant instant() {
            return ara;
        }
    });

    @Test
    void elSiseIntentEsBloquejaCincMinuts() {
        falla(LimitIntents.MAXIM);
        MassaIntentsException e = assertThrows(MassaIntentsException.class, () -> limit.compta(CORREU, IP));
        assertEquals(300, e.segons());
        // majúscules i minúscules són el mateix compte
        assertThrows(MassaIntentsException.class, () -> limit.compta("ADMIN@ribera.local", IP));

        ara = ara.plus(LimitIntents.ESPERA).minusSeconds(1);
        assertThrows(MassaIntentsException.class, () -> limit.compta(CORREU, IP));
        ara = ara.plusSeconds(1);
        assertDoesNotThrow(() -> limit.compta(CORREU, IP));
    }

    @Test
    void nomesBloquejaEixeCorreuDesDEixaIp() {
        falla(LimitIntents.MAXIM);
        assertDoesNotThrow(() -> limit.compta(CORREU, "203.0.113.8"));
        assertDoesNotThrow(() -> limit.compta("persona@ribera.local", IP));
    }

    @Test
    void unLoginCorrecteTornaElCompteAZero() {
        falla(LimitIntents.MAXIM - 1);
        limit.oblida(CORREU, IP);
        assertDoesNotThrow(() -> falla(LimitIntents.MAXIM));
    }

    private void falla(int vegades) {
        for (int i = 0; i < vegades; i++) limit.compta(CORREU, IP);
    }
}
