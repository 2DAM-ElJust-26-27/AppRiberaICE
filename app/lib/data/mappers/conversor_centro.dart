/// Convierte exclusivamente datos JSON en objetos Centro.
library;

import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_contacto.dart';
import 'package:connectant_ribera/data/mappers/conversor_horario.dart';
import 'package:connectant_ribera/data/mappers/conversor_json.dart';

class ConversorCentro {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Centro desdeJson(Map<String, dynamic> json) {
    return Centro(
      id: json['id'],
      nombre: json['nom'],
      tipo: referenciaOpcional(json['tipus']),
      titular: referenciaOpcional(json['titular']),
      gestor: referenciaOpcional(json['gestor']),
      direccion: json['adreca'],
      municipio: referenciaOpcional(json['municipi']),
      codigoPostal: json['codiPostal'],
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      contactos: listaDesdeJson(json['contactes'], ConversorContacto.desdeJson),
      horarios: listaDesdeJson(json['horaris'], ConversorHorario.desdeJson),
      servicios: listaDesdeJson(json['serveis'], ConversorReferencia.desdeJson),
      activo: json['actiu'] ?? true,
    );
  }
}
