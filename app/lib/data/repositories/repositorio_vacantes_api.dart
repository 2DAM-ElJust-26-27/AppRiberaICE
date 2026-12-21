/// Implementación REST de las vacantes: /api/vacants con el token de la sesión.
library;

import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';
import 'package:connectant_ribera/data/mappers/conversor_admin.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioVacantesApi implements RepositorioVacantes {
  final ServicioHttp _http;
  final String? Function() _token;
  RepositorioVacantesApi(this._http, this._token);

  @override
  Future<List<Vacante>> obtenerVacantes({int? municipio, int? categoria}) async {
    final filtros = [
      if (municipio != null) 'municipi=$municipio',
      if (categoria != null) 'categoria=$categoria',
    ].join('&');
    final List datos = await _http.getConToken('/api/vacants${filtros.isEmpty ? '' : '?$filtros'}', _token());
    return [for (final json in datos) ConversorAdmin.vacante(json)];
  }

  @override
  Future<Vacante> obtenerVacante(int id) async =>
      ConversorAdmin.vacante(await _http.getConToken('/api/vacants/$id', _token()));
}
