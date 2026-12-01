/// Muestra los servicios recomendados y las acciones disponibles.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Presenta los candidatos y comunica la selección o el cambio de paso.
List<Widget> resultadosAsistente(BuildContext context, {
  required List<Servicio> servicios, required int paso, required ValueChanged<int> alAbrir,
  required VoidCallback alRetroceder, required VoidCallback alContinuar, required VoidCallback alReiniciar,
}) => [
  Text(tr(context, servicios.isEmpty ? 'sinResultados' : 'recomendaciones'),
    style: Theme.of(context).textTheme.titleLarge),
  if (servicios.isEmpty) Text(tr(context, 'consejoSinResultados')),
  const SizedBox(height: 8),
  for (final servicio in servicios) Card(child: ListTile(
    title: Text(servicio.nombre), subtitle: Text(servicio.descripcion ?? ''),
    onTap: () => alAbrir(servicio.id))),
  const SizedBox(height: 8),
  Wrap(spacing: 8, children: [
    if (paso >= 3) OutlinedButton.icon(onPressed: alRetroceder,
      icon: const Icon(Icons.arrow_back), label: Text(tr(context, 'atras'))),
    // Si quedan preguntas, se permite continuar filtrando.
    if (paso < 3) FilledButton(onPressed: alContinuar, child: Text(tr(context, 'continuarFiltrando'))),
    TextButton(onPressed: alReiniciar, child: Text(tr(context, 'reiniciar'))),
  ]),
];
