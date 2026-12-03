/// Fila de las listas (centros, entidades, servicios): icono redondo, título, subtítulo y flecha.
library;

import 'package:flutter/material.dart';

class TarjetaLista extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final VoidCallback alPulsar;
  const TarjetaLista({super.key, required this.icono, required this.titulo,
    this.subtitulo, required this.alPulsar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: CircleAvatar(radius: 22, backgroundColor: esquema.secondaryContainer,
        child: Icon(icono, color: esquema.onSecondaryContainer)),
      title: Text(titulo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      subtitle: (subtitulo == null || subtitulo!.isEmpty) ? null
        : Text(subtitulo!, style: TextStyle(fontSize: 15, color: esquema.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, color: esquema.onSurfaceVariant),
      onTap: alPulsar,
    ));
  }
}
