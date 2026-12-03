/// Desplegable de servicios (va dentro de la BarraBusqueda); el filtro lo aplica la API.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';

class FiltroCentros extends StatelessWidget {
  final List<Servicio> servicios;
  final int? seleccionado;
  final ValueChanged<int?> alSeleccionar;
  const FiltroCentros({super.key, required this.servicios, required this.seleccionado,
    required this.alSeleccionar});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Row(children: [
      Expanded(child: DropdownButtonHideUnderline(child: DropdownButton<int?>(
        isExpanded: true, value: seleccionado, dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(16),
        icon: Icon(Icons.expand_more, color: esquema.secondary),
        style: TextStyle(fontSize: 17, color: esquema.onSurface),
        items: [DropdownMenuItem(value: null, child: Text(tr(context, 'todosServicios'))),
          for (final servicio in servicios.where((s) => s.tieneCentros))
            DropdownMenuItem(value: servicio.id,
              child: Text(servicio.nombre, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: alSeleccionar,
      ))),
      // Quitar el filtro, como la «x» de una barra de búsqueda.
      if (seleccionado != null)
        IconButton(tooltip: tr(context, 'todosServicios'), icon: const Icon(Icons.close),
          onPressed: () => alSeleccionar(null)),
    ]);
  }
}
