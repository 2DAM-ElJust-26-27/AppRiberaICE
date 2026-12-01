/// Presenta a Kevin al usuario.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class SaludoAsistente extends StatelessWidget {
  const SaludoAsistente({super.key});
  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(color: esquema.secondaryContainer, child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(radius: 28, backgroundColor: esquema.primary,
        foregroundColor: esquema.onPrimary, child: const Icon(Icons.support_agent, size: 30)),
      title: Text(tr(context, 'saludoKevin'), style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(tr(context, 'introduccionKevin')),
    ));
  }
}