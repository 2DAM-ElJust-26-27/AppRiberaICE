/// Representa un campo opcional de una ficha.
library;

import 'package:flutter/material.dart';

/// Si el dato no está disponible, no ocupa espacio.
Widget dato(String etiqueta, Object? valor) {
  if (valor == null) return const SizedBox.shrink();
  return Padding(padding: const EdgeInsets.only(top: 4), child: Text('$etiqueta: $valor'));
}
