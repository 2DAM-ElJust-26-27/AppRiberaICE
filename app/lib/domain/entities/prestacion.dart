/// Entidad que presta un servicio y centros donde se ofrece.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';

class Prestacion {
  final Referencia entidad;
  final List<Referencia> centros;

  const Prestacion(this.entidad, this.centros);
}
