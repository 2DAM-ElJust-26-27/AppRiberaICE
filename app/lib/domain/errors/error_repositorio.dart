/// Contrato de error que puede comunicar cualquier repositorio a la interfaz.
library;

abstract class ErrorRepositorio implements Exception {
  String get mensaje;
  bool get sinConexion;
}
