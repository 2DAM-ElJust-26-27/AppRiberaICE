/// Idioma inicial de la aplicación.
library;

/// Mantiene el valenciano original. Usar --dart-define=IDIOMA=es para castellano.
const String idioma = String.fromEnvironment('IDIOMA', defaultValue: 'ca');
