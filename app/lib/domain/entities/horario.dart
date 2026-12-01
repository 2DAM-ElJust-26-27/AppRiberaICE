/// Horario y su texto disponible para mostrar.
library;

class Horario {
  final String? tipo;
  final String? descripcion;

  const Horario(this.tipo, this.descripcion);

  String get texto => descripcion ?? tipo ?? '';
}
