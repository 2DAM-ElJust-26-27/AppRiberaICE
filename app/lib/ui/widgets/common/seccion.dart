/// Sección de una ficha: tarjeta blanca con título verde.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class Seccion extends StatelessWidget {
  final String titulo;
  final List<Widget> hijos;
  const Seccion(this.titulo, this.hijos, {super.key});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(titulo, style: TextStyle(fontSize: 16,
          fontWeight: FontWeight.bold, color: esquema.primary))),
        const SizedBox(height: 4),
        if (hijos.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(tr(context, 'noConsta'), style: TextStyle(color: esquema.onSurfaceVariant))),
        ...hijos,
      ]),
    ));
  }
}
