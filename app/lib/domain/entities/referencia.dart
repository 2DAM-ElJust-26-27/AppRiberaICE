/// Referencia a otro registro. La identidad se compara por ID.
library;

class Referencia {
  final int id;
  final String nombre;

  const Referencia(this.id, this.nombre);

  /// Dos referencias son iguales si apuntan al mismo registro.
  @override
  bool operator ==(Object otro) => otro is Referencia && otro.id == id;

  @override
  int get hashCode => id.hashCode;
}
