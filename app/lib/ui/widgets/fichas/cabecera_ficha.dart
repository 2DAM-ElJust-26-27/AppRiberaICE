/// Cabecera de una ficha: nombre grande, etiqueta de tipo y dirección.
library;

import 'package:flutter/material.dart';

class CabeceraFicha extends StatelessWidget {
  final String nombre;
  final String? etiqueta;
  final String? direccion;
  const CabeceraFicha({super.key, required this.nombre, this.etiqueta, this.direccion});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(header: true, child: Text(nombre, style: tema.textTheme.headlineSmall)),
      if (etiqueta != null) ...[const SizedBox(height: 8), Chip(label: Text(etiqueta!, softWrap: true, maxLines: 3))],
      if (direccion != null && direccion!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.place_outlined, color: tema.colorScheme.secondary),
          const SizedBox(width: 8),
          Expanded(child: Text(direccion!, style: TextStyle(fontSize: 16, color: tema.colorScheme.onSurfaceVariant))),
        ]),
      ],
    ]);
  }
}
