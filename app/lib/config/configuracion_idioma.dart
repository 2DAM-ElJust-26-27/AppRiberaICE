/// Idioma de la aplicación.
library;

import 'package:flutter/widgets.dart';

/// Idioma al arrancar: valenciano. Usar --dart-define=IDIOMA=es para castellano.
const String _idiomaInicial = String.fromEnvironment('IDIOMA', defaultValue: 'ca');

/// Idioma activo; la app escucha este valor y cambia todos los textos.
final ValueNotifier<Locale> idioma =
    ValueNotifier<Locale>(const Locale(_idiomaInicial == 'es' ? 'es' : 'ca'));
