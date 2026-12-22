/// Muestra el listado y comunica la selección a su consumidor.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/fila_centro.dart';

class ListaCentros extends StatelessWidget {
  final List<Centro> centros;
  final ValueChanged<int> alAbrir;
  /// Lo que va antes de las filas (la barra de búsqueda y el título).
  final List<Widget> cabecera;
  /// Alto que tapa la barra de Kevin cuando está abajo.
  final double huecoAbajo;
  const ListaCentros({super.key, required this.centros, required this.alAbrir, this.cabecera = const [],
    this.huecoAbajo = 0});
  @override
  // Abajo deja sitio para la píldora flotante «Ver el mapa» y la barra de inicio del móvil.
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + huecoAbajo + MediaQuery.paddingOf(context).bottom), children: [
    ...cabecera,
    for (final centro in centros) FilaCentro(centro: centro, alPulsar: () => alAbrir(centro.id)),
  ]);
}
