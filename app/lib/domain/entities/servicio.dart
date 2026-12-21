/// Servicio del directorio con sus filtros y datos de detalle.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/domain/entities/horario.dart';
import 'package:connectant_ribera/domain/entities/prestacion.dart';

class Servicio {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? viaAcceso;
  final String? cobertura;
  final String? observaciones;
  final List<Referencia> colectivos;
  // En la lista: lugar y tipo de centro (opciones del asistente)
  final List<Referencia> municipios;
  final List<Referencia> tiposCentro;
  // En la ficha
  final List<Contacto> contactos;
  final List<Horario> horarios;
  final List<Prestacion> prestaciones;
  /// Solo cuenta en la administración.
  final bool activo;

  Servicio({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.viaAcceso,
    this.cobertura,
    this.observaciones,
    this.colectivos = const [],
    this.municipios = const [],
    this.tiposCentro = const [],
    this.contactos = const [],
    this.horarios = const [],
    this.prestaciones = const [],
    this.activo = true,
  });

  /// Indica si el servicio se presta en algún centro conocido.
  bool get tieneCentros => municipios.isNotEmpty;
}
