/// Contrato de inicio de sesión, registro y cuenta propia.
library;

import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';

abstract class RepositorioCuenta {
  Future<Sesion> iniciarSesion(String correo, String contrasena);
  /// Crea una cuenta de buscador de empleo y la deja con la sesión iniciada.
  Future<Sesion> registrarse(String nombre, String correo, String contrasena);
  Future<Usuario> yo(String token);
  Future<void> cambiarContrasena(String token, String actual, String nueva);
}
