/// Fila de las listas (centros, entidades, servicios): icono redondo, título, subtítulo y flecha.
library;

import 'package:flutter/material.dart';

class TarjetaLista extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final VoidCallback alPulsar;
  /// Más pequeña, para el panel de Kevin.
  final bool compacta;
  const TarjetaLista({super.key, required this.icono, required this.titulo,
    this.subtitulo, required this.alPulsar, this.compacta = false});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(margin: compacta ? const EdgeInsets.symmetric(vertical: 3) : null, child: ListTile(
      dense: compacta,
      contentPadding: EdgeInsets.symmetric(horizontal: compacta ? 10 : 14, vertical: compacta ? 0 : 4),
      leading: CircleAvatar(radius: compacta ? 17 : 22, backgroundColor: esquema.secondaryContainer,
        child: Icon(icono, color: esquema.onSecondaryContainer, size: compacta ? 18 : 24)),
      title: Text(titulo, style: TextStyle(fontSize: compacta ? 15 : 17, fontWeight: FontWeight.bold)),
      subtitle: (subtitulo == null || subtitulo!.isEmpty) ? null
        : Text(subtitulo!, maxLines: compacta ? 2 : null, overflow: compacta ? TextOverflow.ellipsis : null,
            style: TextStyle(fontSize: compacta ? 13 : 15, color: esquema.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, color: esquema.onSurfaceVariant),
      onTap: alPulsar,
    ));
  }
}
