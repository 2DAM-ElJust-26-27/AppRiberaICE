/// Muestra las respuestas ya confirmadas.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';

class ResumenRespuestas extends StatelessWidget {
  final List<Referencia?> respuestas;
  final int paso;
  const ResumenRespuestas({super.key, required this.respuestas, required this.paso});
  @override
  Widget build(BuildContext context) {
    final dadas = [for (var i = 0; i < paso && i < respuestas.length; i++)
      if (respuestas[i] != null) respuestas[i]!.nombre];
    if (dadas.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 4, children: [for (final respuesta in dadas) Chip(
      label: Text(respuesta, softWrap: true, maxLines: 3, style: const TextStyle(fontSize: 13)), visualDensity: VisualDensity.compact)]);
  }
}
