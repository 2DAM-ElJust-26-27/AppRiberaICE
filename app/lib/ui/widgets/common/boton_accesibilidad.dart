/// Botón redondo de accesibilidad: siempre en el mismo sitio (arriba a la derecha).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/hoja_accesibilidad.dart';

class BotonAccesibilidad extends StatelessWidget {
  const BotonAccesibilidad({super.key});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tr(context, 'accesibilidad'),
      onPressed: () => mostrarHojaAccesibilidad(context),
      style: IconButton.styleFrom(
        backgroundColor: esquema.secondaryContainer, foregroundColor: esquema.onSecondaryContainer,
        fixedSize: const Size(48, 48),
        side: BorderSide(color: esquema.outlineVariant)),
      icon: const Icon(Icons.accessibility_new),
    );
  }
}
