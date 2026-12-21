/// Cuenta de usuario tal como la devuelve la API (nunca lleva la contraseña).
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';

class Usuario {
  final int id;
  final String nombre;
  final String correo;
  final Rol rol;
  /// Solo el administrador de ayuntamiento.
  final Referencia? municipio;
  /// Solo el administrador de entidad.
  final Referencia? entidad;
  final bool activo;

  const Usuario({required this.id, required this.nombre, required this.correo, required this.rol,
    this.municipio, this.entidad, this.activo = true});
}
