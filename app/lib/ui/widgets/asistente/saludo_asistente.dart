/// Presenta a Kevin al usuario.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class SaludoAsistente extends StatelessWidget {
  const SaludoAsistente({super.key});
  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 18, backgroundColor: esquema.primary,
          child: Icon(Icons.support_agent, color: esquema.onPrimary, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(context, 'saludoKevin'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(tr(context, 'introduccionKevin'), style: TextStyle(fontSize: 13, color: esquema.onSurfaceVariant)),
        ])),
      ]),
    ));
  }
}
