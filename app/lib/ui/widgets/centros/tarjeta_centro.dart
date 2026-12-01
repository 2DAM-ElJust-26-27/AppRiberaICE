/// Presenta el resumen de un centro seleccionado en el mapa.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Abre la tarjeta inferior; al seleccionar, cierra la tarjeta y delega la ficha.
void mostrarTarjetaCentro(BuildContext context, Centro centro, ValueChanged<int> alAbrir) {
  showModalBottomSheet(context: context, builder: (contextHoja) => Padding(
    padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(centro.nombre, style: Theme.of(contextHoja).textTheme.titleLarge),
        if (centro.tipo != null) Text(centro.tipo!.nombre),
        Text([centro.direccion, centro.municipio?.nombre].whereType<String>().join(', ')),
        const SizedBox(height: 16),
        FilledButton(onPressed: () { Navigator.pop(contextHoja); alAbrir(centro.id); },
          child: Text(tr(contextHoja, 'verFicha'))),
      ],
    ),
  ));
}
