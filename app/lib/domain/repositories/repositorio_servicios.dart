/// Contrato de acceso a servicios, independiente del origen de los datos.
library;

import 'package:connectant_ribera/domain/entities/servicio.dart';

abstract class RepositorioServicios {
  /// Obtiene el listado, aplicando los filtros opcionales.
  Future<List<Servicio>> obtenerServicios({int? colectivo, int? municipio, int? tipo});

  /// Obtiene la ficha completa por identificador.
  Future<Servicio> obtenerServicio(int id);
}
