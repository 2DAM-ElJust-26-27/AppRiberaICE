/// Tamaño de letra elegido en las opciones de accesibilidad.
library;

import 'dart:math';

import 'package:flutter/widgets.dart';

/// Cada tamaño multiplica la letra que el usuario ya tenga puesta en su móvil o navegador.
enum TamanoLetra {
  normal(1),
  grande(1.25),
  muyGrande(1.5);

  final double factor;
  const TamanoLetra(this.factor);
}

/// La app escucha este valor y cambia el tamaño de todos los textos.
final ValueNotifier<TamanoLetra> tamanoLetra = ValueNotifier<TamanoLetra>(TamanoLetra.normal);

/// A partir de aquí los textos no caben en un móvil. Solo limita lo que aumenta la app:
/// si el sistema ya pide una letra mayor, se respeta.
const double _escalaMaxima = 2;

/// Combina la letra del sistema con la elegida en la app.
TextScaler escalarLetra(TextScaler sistema, TamanoLetra tamano) {
  if (tamano == TamanoLetra.normal) return sistema;
  // Con 14 (el texto normal) se sabe cuánto amplía el sistema, aunque no sea lineal.
  final delSistema = sistema.scale(14) / 14;
  return TextScaler.linear(max(delSistema, min(delSistema * tamano.factor, _escalaMaxima)));
}

/// true si la letra es bastante más grande de lo normal, por la app o por el sistema.
/// Los botones que van en fila pasan entonces a ir uno debajo de otro.
bool letraAmpliada(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 >= 1.2;
