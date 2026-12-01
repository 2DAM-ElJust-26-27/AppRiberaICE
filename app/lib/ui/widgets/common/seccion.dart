/// Muestra una sección de ficha y su contenido.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class Seccion extends StatelessWidget {
  final String titulo;
  final List<Widget> hijos;
  const Seccion(this.titulo, this.hijos, {super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [const SizedBox(height: 16),
      Text(titulo, style: Theme.of(context).textTheme.titleMedium),
      if (hijos.isEmpty) Text(tr(context, 'noConsta'), style: const TextStyle(color: Colors.grey)),
      ...hijos,
    ],
  );
}
