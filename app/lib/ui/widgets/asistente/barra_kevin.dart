/// Barra flotante: abre el asistente Kevin y resume las respuestas dadas.
/// Al abrirla, la propia barra crece y dentro aparecen las preguntas: hacia abajo si está
/// arriba de la pantalla, hacia arriba si está abajo (en el móvil).
/// Los botones de la cuenta y de accesibilidad siguen a la derecha.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';

class BarraKevin extends StatelessWidget {
  /// Respuestas ya confirmadas («Persones majors · Sueca»). Vacío: aún no hay filtros.
  final String resumen;
  /// Si el panel de Kevin está desplegado.
  final bool abierto;
  /// Abre o cierra el panel.
  final VoidCallback alAbrir;
  final VoidCallback alQuitarFiltros;
  /// Con sombra cuando flota sobre el mapa.
  final bool flotante;
  /// La barra está abajo de la pantalla: las preguntas salen por encima de la fila.
  final bool abajo;
  /// Lo que aparece dentro de la barra al desplegarla (las preguntas de Kevin).
  final Widget? desplegado;
  /// Botón de la cuenta (iniciar sesión, administración), a la izquierda del de accesibilidad.
  final Widget? botonCuenta;
  const BarraKevin({super.key, required this.resumen, required this.abierto, required this.alAbrir,
    required this.alQuitarFiltros, this.flotante = true, this.abajo = false, this.desplegado, this.botonCuenta});

  /// La fila comparte el ancho con los botones: su letra crece solo hasta aquí, para no
  /// partir las palabras. Dentro de Kevin los textos sí crecen del todo.
  static TextScaler _escala(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

  /// Alto de la fila, sin las preguntas. Con la letra ampliada crece para que quepan dos líneas.
  static double alto(BuildContext context) => letraAmpliada(context)
    ? max(60, _escala(context).scale(17) * 3 + 8) : 60;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final conFiltros = resumen.isNotEmpty;
    final fila = SizedBox(height: alto(context), child: _fila(context, esquema, conFiltros));
    final separador = Divider(height: 1, color: esquema.outlineVariant);
    // Cambios de tamaño dentro de Kevin (de una pregunta a otra), también suaves.
    final preguntas = AnimatedSize(duration: const Duration(milliseconds: 200), curve: Curves.easeOut,
      alignment: Alignment.topCenter, child: desplegado);
    // Despliegue animado en los dos sentidos: crece al abrir y se recoge hacia la fila
    // al cerrar (el contenido se ve mientras se recoge).
    final despliegue = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (hijo, animacion) =>
        SizeTransition(sizeFactor: animacion, axisAlignment: -1, child: hijo),
      layoutBuilder: (actual, anteriores) => Stack(alignment: Alignment.topCenter,
        children: [...anteriores, if (actual != null) actual]),
      child: desplegado == null
        ? const SizedBox(key: ValueKey('plegada'), width: double.infinity)
        : Column(key: const ValueKey('desplegada'), mainAxisSize: MainAxisSize.min,
            children: abajo ? [preguntas, separador] : [separador, preguntas]),
    );
    return Material(
      color: Colors.white,
      elevation: flotante ? 4 : 0,
      shadowColor: Colors.black45,
      // Cerrada: píldora. Abierta: tarjeta redondeada que incluye las preguntas.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: esquema.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min,
        children: abajo ? [despliegue, fila] : [fila, despliegue]),
    );
  }

  /// La fila de siempre: Kevin, el texto, la flecha, la «x» y el botón de accesibilidad.
  Widget _fila(BuildContext context, ColorScheme esquema, bool conFiltros) {
    // En el móvil, con la letra ampliada, el dibujo de Kevin deja su sitio al texto.
    final conDibujo = !letraAmpliada(context) || MediaQuery.sizeOf(context).width >= 480;
    return Row(children: [
          // Toda la parte izquierda abre a Kevin.
          Expanded(child: Semantics(
            button: true,
            label: tr(context, abierto ? 'cerrarKevin' : 'abrirKevin'),
            excludeSemantics: true,
            child: InkWell(
              onTap: alAbrir,
              child: Padding(
                padding: EdgeInsets.only(left: conDibujo ? 10 : 18, right: 4),
                child: Row(children: [
                  if (conDibujo) ...[
                    CircleAvatar(radius: 20, backgroundColor: esquema.primary,
                      child: Icon(Icons.support_agent, color: esquema.onPrimary, size: 22)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: Text(
                    conFiltros ? resumen : tr(context, 'preguntaKevin'),
                    // Hasta dos líneas con cualquier tamaño de letra: el texto se ve entero en lugar
                    // de cortarse con «…». Con la letra normal, dos líneas caben en los 60 px de la barra.
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    textScaler: _escala(context),
                    style: TextStyle(fontSize: 17, color: esquema.onSurface,
                      fontWeight: conFiltros ? FontWeight.bold : FontWeight.normal),
                  )),
                  // Flecha: señala hacia dónde se despliega o se recoge el panel.
                  Icon(abierto == abajo ? Icons.expand_more : Icons.expand_less, color: esquema.secondary),
                ]),
              ),
            ),
          )),
          if (conFiltros)
            IconButton(tooltip: tr(context, 'quitarFiltros'), icon: const Icon(Icons.close),
              onPressed: alQuitarFiltros),
          Container(width: 1, height: 28, color: esquema.outlineVariant,
            margin: const EdgeInsets.symmetric(horizontal: 4)),
          if (botonCuenta != null) ...[botonCuenta!, const SizedBox(width: 6)],
          const BotonAccesibilidad(),
          const SizedBox(width: 6),
        ]);
  }
}
