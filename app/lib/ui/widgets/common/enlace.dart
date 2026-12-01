/// Fila de enlace reutilizable, sin conocimiento de rutas concretas.
library;

import 'package:flutter/material.dart';

/// Crea una fila que ejecuta la acción de navegación recibida.
Widget enlace(String titulo, VoidCallback alPulsar, {String? subtitulo}) {
  return ListTile(contentPadding: EdgeInsets.zero, title: Text(titulo),
    subtitle: subtitulo == null ? null : Text(subtitulo),
    trailing: const Icon(Icons.chevron_right), onTap: alPulsar);
}
