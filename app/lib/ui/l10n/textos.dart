/// Carga los diccionarios y ofrece textos localizados a la interfaz.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:connectant_ribera/ui/l10n/textos_ca.dart';
import 'package:connectant_ribera/ui/l10n/textos_es.dart';
class Textos {
  final Map<String, String> _diccionario;
  const Textos(this._diccionario);

  static const delegado = DelegadoTextos();
  static const idiomas = [Locale('ca'), Locale('es')];

  /// Recupera los textos del idioma activo desde el árbol de widgets.
  static Textos de(BuildContext context) => Localizations.of<Textos>(context, Textos)!;

  /// Traduce la clave y sustituye los parámetros dinámicos, si existen.
  String obtener(String clave, [Map<String, Object> parametros = const {}]) {
    var texto = _diccionario[clave] ?? textosCa[clave] ?? clave;
    for (final parametro in parametros.entries) {
      texto = texto.replaceAll('{${parametro.key}}', '${parametro.value}');
    }
    return texto;
  }
}

class DelegadoTextos extends LocalizationsDelegate<Textos> {
  const DelegadoTextos();

  @override
  bool isSupported(Locale locale) => ['ca', 'es'].contains(locale.languageCode);

  @override
  Future<Textos> load(Locale locale) => SynchronousFuture(
      Textos(locale.languageCode == 'es' ? textosEs : textosCa));

  @override
  bool shouldReload(DelegadoTextos old) => false;
}

/// Atajo para obtener un texto localizado desde cualquier widget.
String tr(BuildContext context, String clave, [Map<String, Object> parametros = const {}]) =>
    Textos.de(context).obtener(clave, parametros);
