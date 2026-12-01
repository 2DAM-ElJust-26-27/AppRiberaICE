/// Contrato de acceso a centros, independiente del origen de los datos.
library;

import 'package:connectant_ribera/domain/entities/centro.dart';

abstract class RepositorioCentros {
  /// Obtiene el listado, aplicando los filtros opcionales.
  Future<List<Centro>> obtenerCentros({int? servicio, int? colectivo, int? municipio, int? tipo});

  /// Obtiene la ficha completa por identificador.
  Future<Centro> obtenerCentro(int id);
}
