/// Representa un fallo de conexión o una respuesta HTTP de error.
library;

import 'package:connectant_ribera/domain/errors/error_repositorio.dart';

class ErrorApi implements ErrorRepositorio {
  final int? codigo; // null = no se ha podido conectar
  @override
  final String mensaje;

  const ErrorApi(this.codigo, this.mensaje);

  @override
  bool get sinConexion => codigo == null;

  @override
  bool get sesionCaducada => codigo == 401;

  @override
  String toString() => mensaje;
}
