/// Medio de contacto de un registro (teléfono, correo o web).
library;

class Contacto {
  final String tipo;   // teléfono, correo, web
  final String valor;

  const Contacto(this.tipo, this.valor);
}
