/// Implementación REST del repositorio de servicios.
library;

import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/data/mappers/conversor_servicio.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioServiciosApi implements RepositorioServicios {
  final ServicioHttp _http;

  RepositorioServiciosApi(this._http);

  /// Delega la petición HTTP y convierte cada resultado a una entidad.
  @override
  Future<List<Servicio>> obtenerServicios({int? colectivo, int? municipio, int? tipo}) async {
    final List datos = await _http.get('/api/serveis', parametros: {
      'collectiu': colectivo,
      'municipi': municipio,
      'tipus': tipo,
    });
    return [for (final json in datos) ConversorServicio.desdeJson(json)];
  }

  /// Solicita la ficha al servicio HTTP y delega su conversión al conversor.
  @override
  Future<Servicio> obtenerServicio(int id) async =>
      ConversorServicio.desdeJson(await _http.get('/api/serveis/$id'));
}
