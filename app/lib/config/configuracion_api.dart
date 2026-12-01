/// Configuración del servidor REST.
library;

import 'package:flutter/foundation.dart';

/// URL configurable mediante --dart-define=API_URL=http://localhost:8080.
const String _urlDefinida = String.fromEnvironment('API_URL');

/// Si no se define nada: en el emulador Android se usa 10.0.2.2 y en el resto localhost.
String get urlApi {
  if (_urlDefinida.isNotEmpty) return _urlDefinida;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080';
  }
  return 'http://localhost:8080';
}