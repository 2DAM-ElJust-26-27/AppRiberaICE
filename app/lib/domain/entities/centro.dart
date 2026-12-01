/// Centro del directorio, con datos opcionales de su ficha.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/domain/entities/horario.dart';

class Centro {
  final int id;
  final String nombre;
  final Referencia? tipo;
  final Referencia? titular;
  final Referencia? gestor;
  final String? direccion;
  final Referencia? municipio;
  final double? latitud;
  final double? longitud;
  // Solo en la ficha
  final List<Contacto> contactos;
  final List<Horario> horarios;
  final List<Referencia> servicios;

  Centro({
    required this.id,
    required this.nombre,
    this.tipo,
    this.titular,
    this.gestor,
    this.direccion,
    this.municipio,
    this.latitud,
    this.longitud,
    this.contactos = const [],
    this.horarios = const [],
    this.servicios = const [],
  });

  /// Solo aparece en el mapa si tiene las dos coordenadas.
  bool get tieneUbicacion => latitud != null && longitud != null;
}
