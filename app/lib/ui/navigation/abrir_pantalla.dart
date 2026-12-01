/// Encapsula la apertura de rutas con Navigator.
library;

import 'package:flutter/material.dart';

/// Apila una pantalla nueva sobre la actual.
void abrirPantalla(BuildContext context, Widget pantalla) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => pantalla));
}
