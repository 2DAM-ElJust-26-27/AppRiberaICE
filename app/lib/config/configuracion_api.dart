/// Configuración del servidor REST.
library;

/// URL configurable mediante --dart-define=API_URL=http://localhost:8080.
/// Para el emulador Android: http://10.0.2.2:8080.
const String urlApi = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');
