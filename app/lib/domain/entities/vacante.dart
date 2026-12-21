/// Oferta de empleo publicada por un ayuntamiento o una entidad.
library;

import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';

class Vacante {
  final int id;
  final String titulo;
  final String? descripcion;
  /// Puesto de trabajo (lista cerrada).
  final Referencia categoria;
  final Referencia municipio;
  /// null = la publica el ayuntamiento.
  final Referencia? entidad;
  final Referencia? centro;
  final int? plazas;
  /// Correo o teléfono para apuntarse.
  final String? contacto;
  /// AAAA-MM-DD
  final String? fechaLimite;
  /// Solo cuenta en la administración.
  final bool activo;

  const Vacante({required this.id, required this.titulo, this.descripcion, required this.categoria,
    required this.municipio, this.entidad, this.centro, this.plazas, this.contacto, this.fechaLimite,
    this.activo = true});

  /// El contacto como Contacto, para reutilizar los botones «Trucar» y «Correu» de las fichas.
  List<Contacto> get contactos {
    final c = contacto;
    if (c == null || c.isEmpty) return const [];
    return [Contacto(c.contains('@') ? 'correu' : 'telèfon', c)];
  }
}
