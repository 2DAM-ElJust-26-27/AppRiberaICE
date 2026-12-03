/// Representa las organizaciones y comunica la selección.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_lista.dart';
import 'package:connectant_ribera/ui/widgets/common/titulo_lista.dart';

class ListaEntidades extends StatelessWidget {
  final List<Entidad> entidades;
  /// Total sin filtrar, para el recuento del título.
  final int total;
  final ValueChanged<int> alAbrir;
  const ListaEntidades({super.key, required this.entidades, required this.total, required this.alAbrir});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
    TituloLista(titulo: tr(context, 'entidades'),
      recuento: tr(context, 'numEntidades', {'cantidad': entidades.length})),
    if (entidades.isEmpty && total > 0) Padding(padding: const EdgeInsets.all(8),
      child: Text(tr(context, 'sinCoincidencias'))),
    for (final entidad in entidades) TarjetaLista(
      icono: Icons.apartment,
      titulo: entidad.nombre,
      subtitulo: [entidad.formaJuridica?.nombre, entidad.municipio?.nombre].whereType<String>().join(' · '),
      alPulsar: () => alAbrir(entidad.id)),
  ]);
}
