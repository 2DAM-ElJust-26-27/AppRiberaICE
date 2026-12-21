/// Vacantes para el buscador de empleo (Kevin). Necesitan la sesión.
library;

import 'package:connectant_ribera/domain/entities/vacante.dart';

abstract class RepositorioVacantes {
  /// Vacantes abiertas, con los filtros de Kevin (null = cualquiera).
  Future<List<Vacante>> obtenerVacantes({int? municipio, int? categoria});
  Future<Vacante> obtenerVacante(int id);
}
