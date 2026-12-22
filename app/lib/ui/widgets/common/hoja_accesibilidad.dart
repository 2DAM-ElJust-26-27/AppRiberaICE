/// Hoja inferior con las opciones de accesibilidad.
///
/// Alto contraste, tamaño de letra e idioma. Cada cambio se aplica al momento en toda la
/// app, también en esta hoja, y dura hasta que se cierra la app.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_contraste.dart';
import 'package:connectant_ribera/config/configuracion_idioma.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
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
          _GrupoOpciones<TamanoLetra>(
            titulo: tr(context, 'tamanoLetra'), valor: tamanoLetra,
            opciones: {
              TamanoLetra.normal: tr(context, 'letraNormal'),
              TamanoLetra.grande: tr(context, 'letraGrande'),
              TamanoLetra.muyGrande: tr(context, 'letraMuyGrande'),
            },
          ),
          const SizedBox(height: 16),
          // Cada idioma se escribe en su propio idioma, para que quien lo busca lo reconozca.
          _GrupoOpciones<Locale>(
            titulo: tr(context, 'idioma'), valor: idioma,
            opciones: {const Locale('ca'): 'Valencià', const Locale('es'): 'Castellano'},
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr(context, 'hecho'))),
        ]),
      ),
    );
  }
}

/// Título y botones para elegir una sola opción. Al pulsar una, cambia [valor] y la app se actualiza.
class _GrupoOpciones<T extends Object> extends StatelessWidget {
  final String titulo;
  final ValueNotifier<T> valor;
  final Map<T, String> opciones;
  const _GrupoOpciones({required this.titulo, required this.valor, required this.opciones});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, child: Text(titulo,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
      const SizedBox(height: 8),
      ValueListenableBuilder<T>(
        valueListenable: valor,
        builder: (context, actual, _) => SegmentedButton<T>(
          segments: [for (final opcion in opciones.entries)
            ButtonSegment(value: opcion.key, label: Text(opcion.value, textAlign: TextAlign.center))],
          selected: {actual},
          showSelectedIcon: false,
          // La elegida va en blanco sobre verde oscuro: se distingue también en alto contraste.
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            selectedBackgroundColor: esquema.primary, selectedForegroundColor: esquema.onPrimary),
          onSelectionChanged: (seleccion) => valor.value = seleccion.first,
        ),
      ),
    ]);
  }
}
