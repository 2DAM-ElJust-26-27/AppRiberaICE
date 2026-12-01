/// Presenta a Kevin al usuario.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';

class SaludoAsistente extends StatelessWidget {
  const SaludoAsistente({super.key});
  @override
  Widget build(BuildContext context) => Card(color: colorSuave, child: ListTile(
    contentPadding: const EdgeInsets.all(16),
    leading: const CircleAvatar(radius: 28, backgroundColor: colorPrincipal,
      foregroundColor: Colors.white, child: Icon(Icons.support_agent, size: 30)),
    title: Text(tr(context, 'saludoKevin'), style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(tr(context, 'introduccionKevin')),
  ));
}