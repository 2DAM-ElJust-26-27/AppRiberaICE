/// Una prestación vista desde la administración: servicio, entidad y centros donde se hace.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';

class PrestacionAdmin {
  final int id;
  final Referencia servicio;
  final Referencia entidad;
  final List<Referencia> centros;
  const PrestacionAdmin({required this.id, required this.servicio, required this.entidad,
    this.centros = const []});
}
