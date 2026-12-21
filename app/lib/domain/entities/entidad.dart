/// Organización del directorio, con sus datos de detalle.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/domain/entities/horario.dart';

class Entidad {
  final int id;
  final String nombre;
  final Referencia? formaJuridica;
  final String? sector;
  final String? direccion;
  final Referencia? municipio;
  final String? codigoPostal;
  // Solo en la ficha
  final List<Contacto> contactos;
  final List<Horario> horarios;
  final List<Referencia> servicios;
  final List<Referencia> centros;
  /// Solo cuenta en la administración.
  final bool activo;

  Entidad({
    required this.id,
    required this.nombre,
    this.formaJuridica,
    this.sector,
    this.direccion,
    this.municipio,
    this.codigoPostal,
    this.contactos = const [],
    this.horarios = const [],
    this.servicios = const [],
    this.centros = const [],
    this.activo = true,
  });
}
