/// Permite elegir un servicio que tenga centros; el filtro lo aplica la API.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';

class FiltroCentros extends StatelessWidget {
  final List<Servicio> servicios;
  final int? seleccionado;
  final ValueChanged<int?> alSeleccionar;
  const FiltroCentros({super.key, required this.servicios, required this.seleccionado,
    required this.alSeleccionar});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorBorde)),
    child: DropdownButtonHideUnderline(child: DropdownButton<int?>(
      isExpanded: true, value: seleccionado, dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      icon: const Icon(Icons.filter_list, color: colorPrincipal),
      items: [DropdownMenuItem(value: null, child: Text(tr(context, 'todosServicios'))),
        for (final servicio in servicios.where((s) => s.tieneCentros))
          DropdownMenuItem(value: servicio.id, child: Text(servicio.nombre, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: alSeleccionar,
    )),
  );
}