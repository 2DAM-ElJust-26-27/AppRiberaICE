/// Presenta a Kevin al usuario.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class SaludoAsistente extends StatelessWidget {
  const SaludoAsistente({super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: const CircleAvatar(child: Icon(Icons.support_agent)),
    title: Text(tr(context, 'saludoKevin')), subtitle: Text(tr(context, 'introduccionKevin')),
  );
}
