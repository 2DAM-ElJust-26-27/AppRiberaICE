/// Convierte exclusivamente datos JSON en objetos Contacto.
library;

import 'package:connectant_ribera/domain/entities/contacto.dart';

class ConversorContacto {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Contacto desdeJson(Map<String, dynamic> json) => Contacto(json['tipus'], json['valor']);
}
