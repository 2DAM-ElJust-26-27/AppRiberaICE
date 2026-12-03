/// Título de una lista con su recuento a la derecha («Centres · 21 resultats»).
library;

import 'package:flutter/material.dart';

class TituloLista extends StatelessWidget {
  final String titulo;
  final String? recuento;
  const TituloLista({super.key, required this.titulo, this.recuento});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Expanded(child: Semantics(header: true, child: Text(titulo,
          style: tema.textTheme.titleLarge?.copyWith(color: tema.colorScheme.primary)))),
        if (recuento != null) Text(recuento!, style: TextStyle(fontSize: 15, color: tema.colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}
