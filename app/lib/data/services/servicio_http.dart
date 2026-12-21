/// Transporte HTTP y decodificación JSON; no conoce entidades ni pantallas.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectant_ribera/data/errors/error_api.dart';

class ServicioHttp {
  final String urlBase;
  final http.Client cliente;

  /// Permite inyectar un cliente HTTP alternativo.
  ServicioHttp(this.urlBase, {http.Client? cliente}) : cliente = cliente ?? http.Client();

  /// Ejecuta GET y devuelve el JSON. No envía parámetros nulos.
  Future<dynamic> get(String ruta, {Map<String, int?> parametros = const {}}) async {
    final valores = <String, String>{
      for (final parametro in parametros.entries)
        if (parametro.value != null) parametro.key: '${parametro.value}',
    };
    final uri = Uri.parse('$urlBase$ruta').replace(queryParameters: valores.isEmpty ? null : valores);

    final http.Response respuesta;
    try {
      // El cliente HTTP realiza la comunicación con el servidor.
      respuesta = await cliente.get(uri);
    } catch (e) {
      throw const ErrorApi(null, 'No s\'ha pogut connectar amb l\'API. Està arrancat Docker?');
    }

    final cuerpo = utf8.decode(respuesta.bodyBytes);
    if (respuesta.statusCode != 200) {
      // El contrato REST mantiene la clave «error» sin traducir.
      throw ErrorApi(respuesta.statusCode, _mensajeError(cuerpo, respuesta.statusCode));
    }
    return jsonDecode(cuerpo);
  }

  /// POST, PUT o DELETE con cuerpo JSON y, si hay sesión, la cabecera Authorization.
  /// Devuelve el JSON de la respuesta (null si la API responde 204 sin cuerpo).
  Future<dynamic> enviar(String metodo, String ruta, {Object? cuerpo, String? token}) async {
    final peticion = http.Request(metodo, Uri.parse('$urlBase$ruta'));
    if (token != null) peticion.headers['Authorization'] = 'Bearer $token';
    if (cuerpo != null) {
      peticion.headers['Content-Type'] = 'application/json';
      peticion.body = jsonEncode(cuerpo);
    }
    return _respuesta(() async => http.Response.fromStream(await cliente.send(peticion)));
  }

  /// GET con token (rutas de administración).
  Future<dynamic> getConToken(String ruta, String? token) => _respuesta(() => cliente.get(
    Uri.parse('$urlBase$ruta'), headers: {if (token != null) 'Authorization': 'Bearer $token'}));

  /// Ejecuta la petición y convierte los códigos de error en ErrorApi.
  Future<dynamic> _respuesta(Future<http.Response> Function() hacer) async {
    final http.Response respuesta;
    try {
      respuesta = await hacer();
    } catch (e) {
      throw const ErrorApi(null, 'No s\'ha pogut connectar amb l\'API. Està arrancat Docker?');
    }
    final cuerpo = utf8.decode(respuesta.bodyBytes);
    if (respuesta.statusCode < 200 || respuesta.statusCode > 299) {
      throw ErrorApi(respuesta.statusCode, _mensajeError(cuerpo, respuesta.statusCode));
    }
    return cuerpo.isEmpty ? null : jsonDecode(cuerpo);
  }

  /// Extrae el mensaje del servidor o devuelve el código HTTP.
  String _mensajeError(String cuerpo, int codigo) {
    try {
      return jsonDecode(cuerpo)['error'] as String;
    } catch (_) {
      return 'Error $codigo';
    }
  }
}
