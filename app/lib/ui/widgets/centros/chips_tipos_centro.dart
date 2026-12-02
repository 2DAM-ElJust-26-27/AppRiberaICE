/// Fila deslizable de píldoras para filtrar por tipo de centro.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';

/// Una píldora por tipo. Pulsar la seleccionada la desmarca (todos los tipos).
class ChipsTiposCentro extends StatelessWidget {
  final List<Referencia> tipos;
  final int? seleccionado;
  final ValueChanged<int?> alSeleccionar;
  const ChipsTiposCentro({super.key, required this.tipos, required this.seleccionado,
    required this.alSeleccionar});

  /// Icono orientativo según el nombre del tipo.
  static IconData icono(String nombre) {
    final n = nombre.toLowerCase();
    if (n.contains('residencial')) return Icons.bed_outlined;
    if (n.contains('dia')) return Icons.wb_sunny_outlined;
    if (n.contains('ocupacional')) return Icons.handyman_outlined;
    if (n.contains('acollida') || n.contains('acogida')) return Icons.night_shelter_outlined;
    if (n.contains('especialitzada') || n.contains('especializada')) return Icons.medical_services_outlined;
    if (n.contains('associativa') || n.contains('asociativa')) return Icons.groups_outlined;
    if (n.contains('serveis socials') || n.contains('servicios sociales')) return Icons.support_agent;
    if (n.contains('social') || n.contains('comunitari')) return Icons.diversity_3_outlined;
    return Icons.place_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tipos.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tipo = tipos[i];
          final marcado = tipo.id == seleccionado;
          return Center(child: ChoiceChip(
            selected: marcado,
            showCheckmark: false,
            avatar: Icon(icono(tipo.nombre), size: 18,
              color: marcado ? Colors.white : esquema.primary),
            label: Text(tipo.nombre),
            labelStyle: TextStyle(color: marcado ? Colors.white : esquema.onSurface,
              fontWeight: FontWeight.w500),
            backgroundColor: Colors.white,
            selectedColor: esquema.primary,
            elevation: 3,
            shadowColor: Colors.black45,
            shape: StadiumBorder(side: BorderSide(
              color: marcado ? esquema.primary : esquema.outlineVariant)),
            onSelected: (_) => alSeleccionar(marcado ? null : tipo.id),
          ));
        },
      ),
    );
  }
}
