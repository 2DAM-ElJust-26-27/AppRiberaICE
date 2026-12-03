/// Barra en forma de píldora con el botón de accesibilidad a la derecha.
/// Es la misma en Centros (mapa y lista) y Entidades.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';

class BarraBusqueda extends StatelessWidget {
  /// Lo que va en medio: un desplegable o un campo de texto.
  final Widget contenido;
  /// Con sombra cuando flota sobre el mapa.
  final bool flotante;
  const BarraBusqueda({super.key, required this.contenido, this.flotante = false});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white,
      elevation: flotante ? 4 : 0,
      shadowColor: Colors.black45,
      shape: StadiumBorder(side: BorderSide(color: esquema.outlineVariant)),
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.only(left: 18, right: 6),
          child: Row(children: [
            Icon(Icons.search, color: esquema.secondary),
            const SizedBox(width: 12),
            Expanded(child: contenido),
            Container(width: 1, height: 28, color: esquema.outlineVariant,
              margin: const EdgeInsets.symmetric(horizontal: 6)),
            const BotonAccesibilidad(),
          ]),
        ),
      ),
    );
  }
}
