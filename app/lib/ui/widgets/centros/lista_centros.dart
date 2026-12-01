/// Muestra el listado y comunica la selección a su consumidor.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/fila_centro.dart';

class ListaCentros extends StatelessWidget {
  final List<Centro> centros;
  final ValueChanged<int> alAbrir;
  const ListaCentros({super.key, required this.centros, required this.alAbrir});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    for (final centro in centros) FilaCentro(centro: centro, alPulsar: () => alAbrir(centro.id)),
  ]);
}