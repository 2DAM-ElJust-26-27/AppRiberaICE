/// Encapsula la apertura de rutas con Navigator.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_flotante.dart';

/// Ruta de una pantalla completa. Abajo y a los lados deja libre la barra de inicio y la
/// isla del móvil, con el color de fondo de la app; arriba ya lo hace la AppBar.
class RutaPantalla<T> extends MaterialPageRoute<T> {
  RutaPantalla({required WidgetBuilder builder}) : super(builder: (context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: SafeArea(top: false, child: Builder(builder: builder))));
}

/// Apila una pantalla nueva sobre la actual.
void abrirPantalla(BuildContext context, Widget pantalla) {
  Navigator.push(context, RutaPantalla<void>(builder: (context) => pantalla));
}

/// Abre una ficha (centro, servicio, entidad, vacante). En el móvil es una pantalla
/// normal; en pantallas amplias es una tarjeta flotante y el mapa se ve de fondo.
/// Tocar fuera de la tarjeta la cierra.
void abrirFicha(BuildContext context, Widget ficha) {
  if (!esPantallaAmplia(context)) return abrirPantalla(context, ficha);
  Navigator.push(context, PageRouteBuilder<void>(
    opaque: false,
    barrierDismissible: true,
    barrierColor: Colors.black12,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, animacion, secundaria) => TarjetaFlotante(hijo: ficha),
    transitionsBuilder: (context, animacion, secundaria, hijo) {
      final curva = CurvedAnimation(parent: animacion, curve: Curves.easeOut);
      return FadeTransition(opacity: curva, child: SlideTransition(
        position: Tween(begin: const Offset(-0.05, 0), end: Offset.zero).animate(curva),
        child: hijo));
    },
  ));
}
