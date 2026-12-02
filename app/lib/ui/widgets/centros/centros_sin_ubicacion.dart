/// Muestra el listado de centros no representables en el mapa.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/fila_centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/tarjeta_centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Los centros sin coordenadas siguen siendo accesibles en una hoja inferior.
void mostrarCentrosSinUbicacion(BuildContext context, List<Centro> centros, ValueChanged<int> alAbrir) {
  showModalBottomSheet(
    context: context,
    constraints: limitesHojaInferior(context),
    useSafeArea: true,
    isScrollControlled: true,
    builder: (contextHoja) => SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(tr(contextHoja, 'centrosSinUbicacion'))),
          for (final centro in centros)
            FilaCentro(centro: centro, alPulsar: () {
              Navigator.pop(contextHoja);
              alAbrir(centro.id);
            }),
        ],
      ),
    ),
  );
}
