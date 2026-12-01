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

  /// Extrae el mensaje del servidor o devuelve el código HTTP.
  String _mensajeError(String cuerpo, int codigo) {
    try {
      return jsonDecode(cuerpo)['error'] as String;
    } catch (_) {
      return 'Error $codigo';
    }
  }
}
