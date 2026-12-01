/// Convierte exclusivamente datos JSON en objetos Referencia.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';

class ConversorReferencia {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Referencia desdeJson(Map<String, dynamic> json) => Referencia(json['id'], json['nom']);
}
