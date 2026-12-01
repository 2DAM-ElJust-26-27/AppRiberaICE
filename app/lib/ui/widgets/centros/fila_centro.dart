/// Representa un centro en una fila.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';

class FilaCentro extends StatelessWidget {
  final Centro centro;
  final VoidCallback alPulsar;
  const FilaCentro({super.key, required this.centro, required this.alPulsar});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: CircleAvatar(backgroundColor: colorSuave, foregroundColor: colorPrincipal,
      child: Icon(centro.tieneUbicacion ? Icons.place : Icons.location_off)),
    title: Text(centro.nombre), subtitle: Text(centro.municipio?.nombre ?? ''),
    trailing: const Icon(Icons.chevron_right), onTap: alPulsar,
  ));
}