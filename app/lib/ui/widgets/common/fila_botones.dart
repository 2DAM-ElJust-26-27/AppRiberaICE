/// Botones de una misma acción, en fila. Con la letra ampliada no caben uno al lado
/// del otro sin partir las palabras, y se ponen uno debajo de otro.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';

class FilaBotones extends StatelessWidget {
  /// Botón pequeño opcional (la flecha de volver): siempre delante del primero.
  final Widget? inicio;
  final Widget primero;
  final Widget segundo;
  /// Parte del ancho que ocupa cada botón cuando van en fila.
  final int anchoPrimero;
  final int anchoSegundo;
  const FilaBotones({super.key, this.inicio, required this.primero, required this.segundo,
    this.anchoPrimero = 1, this.anchoSegundo = 1});

  @override
  Widget build(BuildContext context) {
    final delante = [if (inicio != null) ...[inicio!, const SizedBox(width: 8)]];
    if (letraAmpliada(context)) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [...delante, Expanded(child: primero)]),
        const SizedBox(height: 8),
        segundo,
      ]);
    }
    return Row(children: [
      ...delante,
      Expanded(flex: anchoPrimero, child: primero),
      const SizedBox(width: 8),
      Expanded(flex: anchoSegundo, child: segundo),
    ]);
  }
}
