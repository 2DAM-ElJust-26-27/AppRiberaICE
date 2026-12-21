/// Convierte exclusivamente datos JSON en objetos Servicio.
library;

import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_contacto.dart';
import 'package:connectant_ribera/data/mappers/conversor_horario.dart';
import 'package:connectant_ribera/data/mappers/conversor_prestacion.dart';
import 'package:connectant_ribera/data/mappers/conversor_json.dart';

class ConversorServicio {
  /// Recibe el JSON de la API y construye la entidad correspondiente.
  static Servicio desdeJson(Map<String, dynamic> json) {
    return Servicio(
      id: json['id'],
      nombre: json['nom'],
      descripcion: json['descripcio'],
      viaAcceso: json['viaAcces'],
      cobertura: json['cobertura'],
      observaciones: json['observacions'],
      colectivos: listaDesdeJson(json['collectius'], ConversorReferencia.desdeJson),
      municipios: listaDesdeJson(json['municipis'], ConversorReferencia.desdeJson),
      tiposCentro: listaDesdeJson(json['tipusCentre'], ConversorReferencia.desdeJson),
      contactos: listaDesdeJson(json['contactes'], ConversorContacto.desdeJson),
      horarios: listaDesdeJson(json['horaris'], ConversorHorario.desdeJson),
      prestaciones: listaDesdeJson(json['prestacions'], ConversorPrestacion.desdeJson),
      activo: json['actiu'] ?? true,
    );
  }
}
