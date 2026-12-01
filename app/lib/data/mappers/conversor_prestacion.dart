/// Convierte exclusivamente datos JSON en objetos Prestacion.
library;

import 'package:connectant_ribera/domain/entities/prestacion.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_json.dart';

class ConversorPrestacion {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Prestacion desdeJson(Map<String, dynamic> json) =>
      Prestacion(ConversorReferencia.desdeJson(json['entitat']), listaDesdeJson(json['centres'], ConversorReferencia.desdeJson));
}
