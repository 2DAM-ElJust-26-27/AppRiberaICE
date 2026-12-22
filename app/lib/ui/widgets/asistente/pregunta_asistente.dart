/// Representa la pregunta actual, sus opciones y los botones fijos de abajo.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/asistente/iconos_opciones.dart';
import 'package:connectant_ribera/ui/widgets/common/fila_botones.dart';

/// Opciones visibles antes de pulsar «Ver más opciones».
const int opcionesVisibles = 6;

/// Botones del panel de Kevin: algo más bajos y con letra más pequeña (siguen midiendo más de 44).
final ButtonStyle _compacto = ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(44, 46)),
  textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
);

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
    const SizedBox(height: 6),
    Text('${tr(context, 'pasoPregunta', {'paso': paso + 1})} · ${tr(context, 'coincidencias', {'cantidad': cantidad})}',
      style: TextStyle(fontSize: 13, color: esquema.onSurfaceVariant)),
    const SizedBox(height: 2),
    Semantics(header: true, child: Text(tr(context, preguntas[paso]),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
    const SizedBox(height: 6),
    if (opciones.isEmpty) Text(tr(context, 'sinOpciones')),
    for (final opcion in visibles) _Opcion(nombre: opcion.nombre, icono: iconoOpcion(paso, opcion.nombre),
      cantidad: opciones[opcion]!,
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
  return FilaBotones(
    inicio: paso == 0 ? null : IconButton.outlined(tooltip: tr(context, 'atras'), onPressed: alRetroceder,
      style: IconButton.styleFrom(fixedSize: const Size(46, 46)), icon: const Icon(Icons.arrow_back)),
    anchoPrimero: 2,
    primero: OutlinedButton(onPressed: alCualquiera, style: _compacto,
      child: Text(tr(context, 'cualquiera'))),
    anchoSegundo: 3,
    segundo: FilledButton(onPressed: alVerResultados, style: _compacto,
      child: Text(tr(context, 'verServicios', {'cantidad': cantidad}), textAlign: TextAlign.center, maxLines: 2)),
  );
}

/// Una opción con el icono de lo que representa. La marcada lleva fondo, borde grueso,
/// el icono en blanco sobre verde y un check al final (no solo color).
class _Opcion extends StatelessWidget {
  final String nombre;
  final IconData icono;
  final int cantidad;
  final bool marcada;
  final VoidCallback alPulsar;
  const _Opcion({required this.nombre, required this.icono, required this.cantidad, required this.marcada, required this.alPulsar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      color: marcada ? esquema.secondaryContainer : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: marcada ? esquema.primary : esquema.outlineVariant, width: marcada ? 2 : 1)),
      child: ListTile(
        dense: true,
        minVerticalPadding: 8,
        visualDensity: VisualDensity.compact,
        selected: marcada,
        selectedColor: esquema.onSurface,
        leading: CircleAvatar(radius: 16,
          backgroundColor: marcada ? esquema.primary : esquema.secondaryContainer,
          child: Icon(icono, size: 18, color: marcada ? esquema.onPrimary : esquema.onSecondaryContainer)),
        title: Text(nombre, style: TextStyle(fontSize: 15, fontWeight: marcada ? FontWeight.bold : FontWeight.normal)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('$cantidad', style: TextStyle(fontSize: 14,
            color: marcada ? esquema.primary : esquema.onSurfaceVariant, fontWeight: marcada ? FontWeight.bold : null)),
          if (marcada) ...[const SizedBox(width: 6), Icon(Icons.check_circle, size: 20, color: esquema.primary)],
        ]),
        onTap: alPulsar,
      ),
    );
  }
}
