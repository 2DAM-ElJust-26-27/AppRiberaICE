/// Representa la pregunta actual, sus opciones y acciones.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Compone la pregunta y delega cada acción al propietario del estado.
List<Widget> preguntaAsistente(BuildContext context, {
  required int paso, required int cantidad, required Map<Referencia, int> opciones,
  required Referencia? marcada, required ValueChanged<Referencia?> alResponder,
  required VoidCallback alRetroceder, required VoidCallback alVerResultados,
}) {
  const preguntas = ['pregunta1', 'pregunta2', 'pregunta3'];
  return [
    Text(tr(context, preguntas[paso]), style: Theme.of(context).textTheme.titleLarge),
    Text(tr(context, 'coincidencias', {'cantidad': cantidad})),
    const SizedBox(height: 8),
    if (opciones.isEmpty) Text(tr(context, 'sinOpciones')),
    for (final opcion in opciones.keys) Card(child: ListTile(
      leading: Icon(opcion == marcada ? Icons.check_circle : Icons.circle_outlined),
      title: Text(opcion.nombre), trailing: Text('${opciones[opcion]}'),
      onTap: () => alResponder(opcion))),
    TextButton(onPressed: () => alResponder(null), child: Text(tr(context, 'cualquiera'))),
    const SizedBox(height: 8),
    Wrap(spacing: 8, children: [
      if (paso > 0) OutlinedButton.icon(onPressed: alRetroceder,
        icon: const Icon(Icons.arrow_back), label: Text(tr(context, 'atras'))),
      FilledButton(onPressed: alVerResultados,
        child: Text(tr(context, 'verResultados', {'cantidad': cantidad}))),
    ]),
  ];
}
