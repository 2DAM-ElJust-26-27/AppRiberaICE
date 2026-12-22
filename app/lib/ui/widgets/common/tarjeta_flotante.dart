/// Diseño adaptativo de paneles y fichas: en el móvil ocupan todo el ancho y en
/// pantallas anchas (tablet apaisada, web, escritorio) son tarjetas flotantes con
/// un ancho máximo, para que el mapa se siga viendo de fondo.
library;

import 'package:flutter/material.dart';

/// A partir de este ancho la pantalla se considera amplia.
const double anchoPantallaAmplia = 720;

/// Ancho máximo de Kevin, las fichas y las hojas inferiores en pantallas amplias.
const double anchoMaximoTarjeta = 480;

bool esPantallaAmplia(BuildContext context) =>
  MediaQuery.sizeOf(context).width >= anchoPantallaAmplia;

/// Tarjeta flotante a la izquierda, con márgenes, que envuelve una pantalla completa.
class TarjetaFlotante extends StatelessWidget {
  final Widget hijo;
  const TarjetaFlotante({super.key, required this.hijo});

  @override
  Widget build(BuildContext context) => SafeArea(child: Padding(
    padding: const EdgeInsets.all(16),
    child: Align(alignment: Alignment.centerLeft, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: anchoMaximoTarjeta),
      child: Material(
        elevation: 6,
        shadowColor: Colors.black45,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: hijo,
      ),
    )),
  ));
}
