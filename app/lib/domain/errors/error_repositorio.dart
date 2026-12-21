/// Contrato de error que puede comunicar cualquier repositorio a la interfaz.
library;

abstract class ErrorRepositorio implements Exception {
  String get mensaje;
  bool get sinConexion;
  /// La API no acepta la sesión (no hay token o ha caducado): hay que volver a entrar.
  bool get sesionCaducada => false;
}
