/// Representa las organizaciones y comunica la selección.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';

class ListaEntidades extends StatelessWidget {
  final List<Entidad> entidades;
  final ValueChanged<int> alAbrir;
  const ListaEntidades({super.key, required this.entidades, required this.alAbrir});
  @override
  Widget build(BuildContext context) => ListView(children: [
    for (final entidad in entidades) ListTile(
      leading: const Icon(Icons.apartment), title: Text(entidad.nombre),
      subtitle: Text([entidad.formaJuridica?.nombre, entidad.municipio?.nombre].whereType<String>().join(' · ')),
      onTap: () => alAbrir(entidad.id)),
  ]);
}
