/// Contrato de acceso a entidades, independiente del origen de los datos.
library;

import 'package:connectant_ribera/domain/entities/entidad.dart';

abstract class RepositorioEntidades {
  /// Obtiene el listado.
  Future<List<Entidad>> obtenerEntidades();

  /// Obtiene la ficha completa por identificador.
  Future<Entidad> obtenerEntidad(int id);
}
