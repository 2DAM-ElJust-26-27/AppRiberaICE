/// Listas para los desplegables de los formularios de administración.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';

class Catalogos {
  final List<Referencia> municipios;
  final List<Referencia> tiposCentro;
  final List<Referencia> formasJuridicas;
  final List<Referencia> colectivos;
  /// Puestos de trabajo de las vacantes.
  final List<Referencia> categoriasEmpleo;
  const Catalogos({required this.municipios, required this.tiposCentro,
    required this.formasJuridicas, required this.colectivos, this.categoriasEmpleo = const []});
}
