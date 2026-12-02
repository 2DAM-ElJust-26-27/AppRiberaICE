/// Barra flotante para elegir un servicio que tenga centros; el filtro lo aplica la API.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';

/// Píldora blanca con sombra que flota sobre el mapa, como una barra de búsqueda.
class FiltroCentros extends StatelessWidget {
  final List<Servicio> servicios;
  final int? seleccionado;
  final ValueChanged<int?> alSeleccionar;
  const FiltroCentros({super.key, required this.servicios, required this.seleccionado,
    required this.alSeleccionar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black45,
      shape: StadiumBorder(side: BorderSide(color: esquema.outlineVariant)),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 8),
        child: Row(children: [
          Icon(Icons.search, color: esquema.primary),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonHideUnderline(child: DropdownButton<int?>(
            isExpanded: true, value: seleccionado, dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            icon: Icon(Icons.expand_more, color: esquema.primary),
            style: Theme.of(context).textTheme.titleMedium,
            items: [DropdownMenuItem(value: null, child: Text(tr(context, 'todosServicios'))),
              for (final servicio in servicios.where((s) => s.tieneCentros))
                DropdownMenuItem(value: servicio.id,
                  child: Text(servicio.nombre, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: alSeleccionar,
          ))),
          // Botón para quitar el filtro, como la «x» de una barra de búsqueda.
          if (seleccionado != null)
            IconButton(
              tooltip: tr(context, 'todosServicios'),
              icon: const Icon(Icons.close),
              onPressed: () => alSeleccionar(null),
            ),
        ]),
      ),
    );
  }
}
