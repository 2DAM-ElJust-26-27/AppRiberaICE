/// Implementación REST del repositorio de centros.
library;

import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/data/mappers/conversor_centro.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioCentrosApi implements RepositorioCentros {
  final ServicioHttp _http;

  RepositorioCentrosApi(this._http);

  /// Delega la petición HTTP y convierte cada resultado a una entidad.
  @override
  Future<List<Centro>> obtenerCentros({int? servicio, int? colectivo, int? municipio, int? tipo}) async {
    final List datos = await _http.get('/api/centres', parametros: {
      'servei': servicio,
      'collectiu': colectivo,
      'municipi': municipio,
      'tipus': tipo,
    });
    return [for (final json in datos) ConversorCentro.desdeJson(json)];
  }

  /// Solicita la ficha al servicio HTTP y delega su conversión al conversor.
  @override
  Future<Centro> obtenerCentro(int id) async =>
      ConversorCentro.desdeJson(await _http.get('/api/centres/$id'));
}
