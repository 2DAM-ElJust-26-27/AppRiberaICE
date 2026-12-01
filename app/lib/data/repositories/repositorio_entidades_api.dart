/// Implementación REST del repositorio de entidades.
library;

import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/data/mappers/conversor_entidad.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioEntidadesApi implements RepositorioEntidades {
  final ServicioHttp _http;

  RepositorioEntidadesApi(this._http);

  /// Delega la petición HTTP y convierte cada resultado a una entidad.
  @override
  Future<List<Entidad>> obtenerEntidades() async {
    final List datos = await _http.get('/api/entitats');
    return [for (final json in datos) ConversorEntidad.desdeJson(json)];
  }

  /// Solicita la ficha al servicio HTTP y delega su conversión al conversor.
  @override
  Future<Entidad> obtenerEntidad(int id) async =>
      ConversorEntidad.desdeJson(await _http.get('/api/entitats/$id'));
}
