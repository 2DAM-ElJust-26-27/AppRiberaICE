/// Botón redondo de la cuenta, junto al de accesibilidad. Con sesión iniciada se rellena.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';

class BotonCuenta extends StatelessWidget {
  final GestorSesion sesion;
  final void Function(BuildContext) alPulsar;
  const BotonCuenta({super.key, required this.sesion, required this.alPulsar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Sesion?>(valueListenable: sesion.actual, builder: (context, actual, _) =>
      IconButton(
        tooltip: actual == null ? tr(context, 'iniciarSesion') : tr(context, 'miCuenta'),
        onPressed: () => alPulsar(context),
        style: IconButton.styleFrom(
          backgroundColor: actual == null ? esquema.secondaryContainer : esquema.primary,
          foregroundColor: actual == null ? esquema.onSecondaryContainer : esquema.onPrimary,
          fixedSize: const Size(48, 48),
          side: BorderSide(color: esquema.outlineVariant)),
        icon: Icon(actual == null ? Icons.person_outline : Icons.person),
      ));
  }
}
