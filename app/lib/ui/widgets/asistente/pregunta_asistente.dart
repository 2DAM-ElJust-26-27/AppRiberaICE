/// Representa la pregunta actual, sus opciones y los botones fijos de abajo.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Opciones visibles antes de pulsar «Ver más opciones».
const int opcionesVisibles = 4;

/// Progreso, pregunta y opciones. Delega cada acción al propietario del estado.
List<Widget> preguntaAsistente(BuildContext context, {
  required int paso, required int cantidad, required Map<Referencia, int> opciones,
  required Referencia? marcada, required bool verTodas,
  required ValueChanged<Referencia?> alResponder, required VoidCallback alVerTodas,
}) {
  const preguntas = ['pregunta1', 'pregunta2', 'pregunta3'];
  final esquema = Theme.of(context).colorScheme;
  final lista = opciones.keys.toList();
  final visibles = verTodas ? lista : lista.take(opcionesVisibles).toList();
  return [
    // Barra de progreso de tres tramos.
    Semantics(label: tr(context, 'pasoPregunta', {'paso': paso + 1}), child: ExcludeSemantics(child: Row(children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(child: Container(height: 6, decoration: BoxDecoration(borderRadius: BorderRadius.circular(3),
          color: i <= paso ? esquema.primary : esquema.outlineVariant))),
      ],
    ]))),
    const SizedBox(height: 8),
    Text('${tr(context, 'pasoPregunta', {'paso': paso + 1})} · ${tr(context, 'coincidencias', {'cantidad': cantidad})}',
      style: TextStyle(fontSize: 14, color: esquema.onSurfaceVariant)),
    const SizedBox(height: 4),
    Semantics(header: true, child: Text(tr(context, preguntas[paso]),
      style: Theme.of(context).textTheme.titleLarge)),
    const SizedBox(height: 10),
    if (opciones.isEmpty) Text(tr(context, 'sinOpciones')),
    for (final opcion in visibles) _Opcion(nombre: opcion.nombre, cantidad: opciones[opcion]!,
      marcada: opcion == marcada, alPulsar: () => alResponder(opcion)),
    if (lista.length > opcionesVisibles)
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: alVerTodas,
        child: Text(verTodas ? tr(context, 'verMenosOpciones')
          : tr(context, 'verMasOpciones', {'cantidad': lista.length - opcionesVisibles})))),
  ];
}

/// Botones fijos de abajo: Atrás (si hay), Cualquiera y Ver los N servicios.
Widget botonesPregunta(BuildContext context, {required int paso, required int cantidad,
  required VoidCallback alRetroceder, required VoidCallback alCualquiera, required VoidCallback alVerResultados}) {
  return Row(children: [
    if (paso > 0) ...[
      IconButton.outlined(tooltip: tr(context, 'atras'), onPressed: alRetroceder,
        style: IconButton.styleFrom(fixedSize: const Size(52, 52)), icon: const Icon(Icons.arrow_back)),
      const SizedBox(width: 8),
    ],
    Expanded(flex: 2, child: OutlinedButton(onPressed: alCualquiera, child: Text(tr(context, 'cualquiera')))),
    const SizedBox(width: 8),
    Expanded(flex: 3, child: FilledButton(onPressed: alVerResultados,
      child: Text(tr(context, 'verServicios', {'cantidad': cantidad}), textAlign: TextAlign.center, maxLines: 2))),
  ]);
}

/// Una opción: la marcada lleva fondo, borde grueso y un check (no solo color).
class _Opcion extends StatelessWidget {
  final String nombre;
  final int cantidad;
  final bool marcada;
  final VoidCallback alPulsar;
  const _Opcion({required this.nombre, required this.cantidad, required this.marcada, required this.alPulsar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(
      color: marcada ? esquema.secondaryContainer : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: marcada ? esquema.primary : esquema.outlineVariant, width: marcada ? 2 : 1)),
      child: ListTile(
        selected: marcada,
        selectedColor: esquema.onSurface,
        leading: Icon(marcada ? Icons.check_circle : Icons.circle_outlined,
          color: marcada ? esquema.primary : esquema.onSurfaceVariant),
        title: Text(nombre, style: TextStyle(fontSize: 17, fontWeight: marcada ? FontWeight.bold : FontWeight.normal)),
        trailing: Text('$cantidad', style: TextStyle(fontSize: 15,
          color: marcada ? esquema.primary : esquema.onSurfaceVariant, fontWeight: marcada ? FontWeight.bold : null)),
        onTap: alPulsar,
      ),
    );
  }
}
