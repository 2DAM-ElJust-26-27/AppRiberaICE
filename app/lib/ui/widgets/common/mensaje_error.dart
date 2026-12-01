/// Presenta los errores de carga.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/domain/errors/error_repositorio.dart';

class MensajeError extends StatelessWidget {
  final Object? error;
  const MensajeError(this.error, {super.key});

  @override
  Widget build(BuildContext context) {
    final fallo = error;
    // Los mensajes del servidor se mantienen; el error local se traduce.
    final mensaje = fallo is ErrorRepositorio && fallo.sinConexion
        ? tr(context, 'errorConexion') : fallo is ErrorRepositorio ? fallo.mensaje : '$fallo';
    return Center(child: Padding(padding: const EdgeInsets.all(24),
      child: Text(mensaje, textAlign: TextAlign.center)));
  }
}
