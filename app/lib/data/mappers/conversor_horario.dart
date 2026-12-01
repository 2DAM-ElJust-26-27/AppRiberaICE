/// Convierte exclusivamente datos JSON en objetos Horario.
library;

import 'package:connectant_ribera/domain/entities/horario.dart';

class ConversorHorario {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Horario desdeJson(Map<String, dynamic> json) => Horario(json['tipus'], json['descripcio']);
}
