/// Representa un centro en una fila.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';

class FilaCentro extends StatelessWidget {
  final Centro centro;
  final VoidCallback alPulsar;
  const FilaCentro({super.key, required this.centro, required this.alPulsar});
  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(child: ListTile(
      leading: CircleAvatar(backgroundColor: esquema.secondaryContainer, foregroundColor: esquema.primary,
        child: Icon(centro.tieneUbicacion ? Icons.place : Icons.location_off)),
      title: Text(centro.nombre), subtitle: Text(centro.municipio?.nombre ?? ''),
      trailing: const Icon(Icons.chevron_right), onTap: alPulsar,
    ));
  }
}