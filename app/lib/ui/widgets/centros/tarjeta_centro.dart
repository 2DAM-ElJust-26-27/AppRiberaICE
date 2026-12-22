/// Presenta el resumen de un centro seleccionado en el mapa.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_flotante.dart';

/// Abre la tarjeta inferior; al seleccionar, cierra la tarjeta y delega la ficha.
void mostrarTarjetaCentro(BuildContext context, Centro centro, ValueChanged<int> alAbrir) {
  showModalBottomSheet(
    context: context,
    // Ocupa todo el ancho en el móvil; en pantallas grandes se limita para no estirarse.
    constraints: limitesHojaInferior(context),
    // Respeta la barra de estado y deja que la hoja crezca si el texto es grande.
    useSafeArea: true,
    isScrollControlled: true,
    builder: (contextHoja) => _TarjetaCentro(
      centro: centro,
      alAbrir: () {
        Navigator.pop(contextHoja);
        alAbrir(centro.id);
      },
    ),
  );
}

/// Ancho de las hojas inferiores: completo en el móvil y como Kevin en pantallas amplias.
BoxConstraints limitesHojaInferior(BuildContext context) {
  final ancho = MediaQuery.sizeOf(context).width;
  return BoxConstraints(maxWidth: esPantallaAmplia(context) ? anchoMaximoTarjeta : ancho);
}

class _TarjetaCentro extends StatelessWidget {
  final Centro centro;
  final VoidCallback alAbrir;

  const _TarjetaCentro({required this.centro, required this.alAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final direccion = [centro.direccion, centro.municipio?.nombre].whereType<String>().join(', ');

    // SafeArea abajo: el botón queda por encima de la barra de navegación del móvil.
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        // El asa de arrastre ya deja espacio arriba.
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: tema.colorScheme.secondaryContainer,
                  child: Icon(Icons.location_city, color: tema.colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    centro.nombre,
                    style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (centro.tipo != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Chip(
                  avatar: Icon(Icons.category_outlined, size: 18, color: tema.colorScheme.primary),
                  label: Text(centro.tipo!.nombre, softWrap: true, maxLines: 3),
                ),
              ),
            if (direccion.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place_outlined, color: tema.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(direccion, style: tema.textTheme.bodyLarge)),
                ],
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: alAbrir,
                icon: const Icon(Icons.arrow_forward),
                label: Text(tr(context, 'verFicha')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
