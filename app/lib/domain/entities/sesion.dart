/// Sesión iniciada: el token para las peticiones de administración y el usuario.
library;

import 'package:connectant_ribera/domain/entities/usuario.dart';

class Sesion {
  final String token;
  final Usuario usuario;
  const Sesion(this.token, this.usuario);
}
