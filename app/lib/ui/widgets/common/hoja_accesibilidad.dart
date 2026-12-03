/// Hoja inferior con las opciones de accesibilidad.
///
/// El alto contraste funciona. La mida de letra y el idioma se muestran
/// desactivados con la etiqueta «Próximamente»: se verán, pero aún no se pueden cambiar.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_contraste.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/centros/tarjeta_centro.dart';

void mostrarHojaAccesibilidad(BuildContext context) {
  showModalBottomSheet(
    context: context,
    constraints: limitesHojaInferior(context),
    useSafeArea: true,
    isScrollControlled: true,
    builder: (contextHoja) => const _HojaAccesibilidad(),
  );
}

class _HojaAccesibilidad extends StatelessWidget {
  const _HojaAccesibilidad();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Text(tr(context, 'accesibilidad'),
              style: tema.textTheme.titleLarge?.copyWith(color: esquema.primary))),
            IconButton(tooltip: tr(context, 'cerrar'), icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 8),
          // Alto contraste: funciona. El interruptor se actualiza al cambiar el valor.
          ValueListenableBuilder<bool>(
            valueListenable: altoContraste,
            builder: (context, activo, _) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: CircleAvatar(radius: 22, backgroundColor: esquema.secondaryContainer,
                child: Icon(Icons.contrast, color: esquema.onSecondaryContainer)),
              title: Text(tr(context, 'altoContraste'), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tr(context, 'altoContrasteDetalle')),
              value: activo,
              onChanged: (valor) => altoContraste.value = valor,
            ),
          ),
          const SizedBox(height: 16),
          _OpcionProximamente(
            titulo: tr(context, 'tamanoLetra'),
            opciones: [tr(context, 'letraNormal'), tr(context, 'letraGrande'), tr(context, 'letraMuyGrande')],
          ),
          const SizedBox(height: 16),
          const _OpcionProximamente(titulo: null, opciones: ['Valencià', 'Castellano']),
          const SizedBox(height: 8),
          Text(tr(context, 'proximamenteDetalle'), style: tema.textTheme.bodyMedium
            ?.copyWith(color: esquema.onSurfaceVariant)),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr(context, 'hecho'))),
        ]),
      ),
    );
  }
}

/// Grupo de opciones visible pero desactivado, con la etiqueta «Próximamente».
/// Si [titulo] es null se usa «Idioma».
class _OpcionProximamente extends StatelessWidget {
  final String? titulo;
  final List<String> opciones;
  const _OpcionProximamente({required this.titulo, required this.opciones});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Text(titulo ?? tr(context, 'idioma'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: esquema.secondaryContainer, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: esquema.outlineVariant)),
          child: Text(tr(context, 'proximamente'),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: esquema.onSecondaryContainer)),
        ),
      ]),
      const SizedBox(height: 8),
      // onSelectionChanged null = desactivado: se ve la opción, pero no se puede cambiar.
      SegmentedButton<int>(
        segments: [for (var i = 0; i < opciones.length; i++)
          ButtonSegment(value: i, label: Text(opciones[i]))],
        selected: const {0},
        showSelectedIcon: false,
        onSelectionChanged: null,
      ),
    ]);
  }
}
