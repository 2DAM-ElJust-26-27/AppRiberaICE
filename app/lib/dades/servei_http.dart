import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error d'una petició: l'API no respon o ha tornat un 400, 404 o 500.
class ErrorApi implements Exception {
  final int? codi;          // null = no s'ha pogut connectar
  final String missatge;

  const ErrorApi(this.codi, this.missatge);

  @override
  String toString() => missatge;
}

/// Capa HTTP: només sap fer peticions GET i tornar el JSON. No coneix els centres ni els serveis.
class ServeiHttp {
  final String urlBase;
  final http.Client client;

  /// El [client] es pot canviar a les proves per un de fals (MockClient).
  ServeiHttp(this.urlBase, {http.Client? client}) : client = client ?? http.Client();

  /// GET a [ruta]. Els [parametres] null no s'envien (?municipi=7&tipus=4).
  Future<dynamic> get(String ruta, {Map<String, int?> parametres = const {}}) async {
    final valors = <String, String>{
      for (final p in parametres.entries)
        if (p.value != null) p.key: '${p.value}',
    };
    final uri = Uri.parse('$urlBase$ruta').replace(queryParameters: valors.isEmpty ? null : valors);

    final http.Response resposta;
    try {
      resposta = await client.get(uri);
    } catch (e) {
      throw const ErrorApi(null, 'No s\'ha pogut connectar amb l\'API. Està arrancat Docker?');
    }

    final cos = utf8.decode(resposta.bodyBytes);
    if (resposta.statusCode != 200) {
      // El contracte de l'API: els errors porten {"error": "missatge"}
      throw ErrorApi(resposta.statusCode, _missatgeError(cos, resposta.statusCode));
    }
    return jsonDecode(cos);
  }

  String _missatgeError(String cos, int codi) {
    try {
      return jsonDecode(cos)['error'] as String;
    } catch (_) {
      return 'Error $codi';
    }
  }
}
