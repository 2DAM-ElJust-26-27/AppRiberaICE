/// Calcula las opciones del asistente a partir de los servicios candidatos.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
/// Cuenta cuántos servicios corresponden a cada opción del paso actual.
Map<Referencia, int> contarOpciones(List<Servicio> servicios, int paso) {
  final recuentos = <Referencia, int>{};
  for (final servicio in servicios) {
    final valores = [servicio.colectivos, servicio.municipios, servicio.tiposCentro][paso];
    for (final valor in valores) {
      recuentos[valor] = (recuentos[valor] ?? 0) + 1;
    }
  }
  return recuentos;
}
