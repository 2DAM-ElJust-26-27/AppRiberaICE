/// Representa las organizaciones y comunica la selección.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';

class ListaEntidades extends StatelessWidget {
  final List<Entidad> entidades;
  final ValueChanged<int> alAbrir;
  const ListaEntidades({super.key, required this.entidades, required this.alAbrir});
  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final entidad in entidades) Card(child: ListTile(
        leading: CircleAvatar(backgroundColor: esquema.secondaryContainer,
          foregroundColor: esquema.primary, child: const Icon(Icons.apartment)),
        title: Text(entidad.nombre),
        subtitle: Text([entidad.formaJuridica?.nombre, entidad.municipio?.nombre].whereType<String>().join(' · ')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => alAbrir(entidad.id))),
    ]);
  }
}