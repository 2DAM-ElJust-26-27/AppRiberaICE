/// Sesión de la app. Es un ValueNotifier (de Flutter, como el del alto contraste):
/// las pantallas que dependen de la sesión se reconstruyen solas al entrar o salir.
/// La sesión vive en memoria: al cerrar la app hay que volver a entrar.
library;

import 'package:flutter/foundation.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_cuenta.dart';

class GestorSesion {
  final RepositorioCuenta repositorio;
  final ValueNotifier<Sesion?> actual = ValueNotifier<Sesion?>(null);
  GestorSesion(this.repositorio);

  String? get token => actual.value?.token;
  Usuario? get usuario => actual.value?.usuario;

  /// ¿El usuario tiene alguno de estos roles?
  bool tieneRol(Set<Rol> roles) {
    final u = usuario;
    return u != null && roles.contains(u.rol);
  }

  Future<void> entrar(String correo, String contrasena) async {
    actual.value = await repositorio.iniciarSesion(correo.trim(), contrasena);
  }

  Future<void> registrarse(String nombre, String correo, String contrasena) async {
    actual.value = await repositorio.registrarse(nombre.trim(), correo.trim(), contrasena);
  }

  Future<void> cambiarContrasena(String actualContrasena, String nueva) async {
    final t = token;
    if (t != null) await repositorio.cambiarContrasena(t, actualContrasena, nueva);
  }

  void salir() => actual.value = null;
}
