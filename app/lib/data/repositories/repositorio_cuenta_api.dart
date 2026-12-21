/// Implementación REST de la cuenta: /api/auth/...
library;

import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_cuenta.dart';
import 'package:connectant_ribera/data/mappers/conversor_admin.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioCuentaApi implements RepositorioCuenta {
  final ServicioHttp _http;
  RepositorioCuentaApi(this._http);

  @override
  Future<Sesion> iniciarSesion(String correo, String contrasena) async => ConversorAdmin.sesion(
    await _http.enviar('POST', '/api/auth/login', cuerpo: {'correu': correo, 'contrasenya': contrasena}));

  @override
  Future<Sesion> registrarse(String nombre, String correo, String contrasena) async => ConversorAdmin.sesion(
    await _http.enviar('POST', '/api/auth/registre',
      cuerpo: {'nom': nombre, 'correu': correo, 'contrasenya': contrasena}));

  @override
  Future<Usuario> yo(String token) async => ConversorAdmin.usuario(await _http.getConToken('/api/auth/jo', token));

  @override
  Future<void> cambiarContrasena(String token, String actual, String nueva) =>
    _http.enviar('PUT', '/api/auth/contrasenya', token: token, cuerpo: {'actual': actual, 'nova': nueva});
}
