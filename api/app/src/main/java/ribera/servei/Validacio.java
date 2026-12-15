package ribera.servei;

import ribera.model.Filtre;

/** Comprovacions comunes dels paràmetres. Els ID generats per PostgreSQL són sempre positius. */
final class Validacio {

    private Validacio() {
    }

    static void id(long id) {
        if (id <= 0) {
            throw new ParametreInvalidException("L'id ha de ser un número positiu");
        }
    }

    static void filtre(Filtre f) {
        for (Long valor : new Long[]{f.collectiuId(), f.municipiId(), f.tipusCentreId(), f.serveiId()}) {
            if (valor != null) id(valor);
        }
    }
}
