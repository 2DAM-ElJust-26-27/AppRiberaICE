/// Configuración del servidor REST.
library;

import 'package:flutter/foundation.dart';

/// URL configurable mediante --dart-define=API_URL=http://localhost:8080.
const String _urlDefinida = String.fromEnvironment('API_URL');

/// Si no se define nada:
///  - Web publicada (servida por la propia API): el mismo dominio desde el que se abre.
///  - Web en local (flutter run -d chrome): localhost:8080.
///  - Emulador Android: 10.0.2.2:8080.
String get urlApi {
  if (_urlDefinida.isNotEmpty) return _urlDefinida;
  if (kIsWeb) {
    final host = Uri.base.host;
    final local = host == 'localhost' || host == '127.0.0.1';
    // En local, flutter run abre la web en otro puerto; la API sigue en el 8080
    if (!local || Uri.base.port == 8080) return Uri.base.origin;
    return 'http://localhost:8080';
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080';
  }
  return 'http://localhost:8080';
}