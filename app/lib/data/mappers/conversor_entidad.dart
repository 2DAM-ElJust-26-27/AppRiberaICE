/// Convierte exclusivamente datos JSON en objetos Entidad.
library;

import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_contacto.dart';
import 'package:connectant_ribera/data/mappers/conversor_horario.dart';
import 'package:connectant_ribera/data/mappers/conversor_json.dart';

class ConversorEntidad {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Entidad desdeJson(Map<String, dynamic> json) {
    return Entidad(
      id: json['id'],
      nombre: json['nom'],
      formaJuridica: referenciaOpcional(json['formaJuridica']),
      sector: json['sector'],
      direccion: json['adreca'],
      municipio: referenciaOpcional(json['municipi']),
      codigoPostal: json['codiPostal'],
      contactos: listaDesdeJson(json['contactes'], ConversorContacto.desdeJson),
      horarios: listaDesdeJson(json['horaris'], ConversorHorario.desdeJson),
      servicios: listaDesdeJson(json['serveis'], ConversorReferencia.desdeJson),
      centros: listaDesdeJson(json['centres'], ConversorReferencia.desdeJson),
      activo: json['actiu'] ?? true,
    );
  }
}
