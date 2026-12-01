/// Botón de la barra superior que activa o quita el alto contraste.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_contraste.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class BotonContraste extends StatelessWidget {
  const BotonContraste({super.key});
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => altoContraste.value = !altoContraste.value,
    icon: const Icon(Icons.contrast), label: Text(tr(context, 'contraste')),
    style: TextButton.styleFrom(foregroundColor: Colors.white),
  );
}