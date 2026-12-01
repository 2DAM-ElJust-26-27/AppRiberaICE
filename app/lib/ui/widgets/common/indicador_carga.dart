/// Muestra el indicador de espera.
library;

import 'package:flutter/material.dart';

class IndicadorCarga extends StatelessWidget {
  const IndicadorCarga({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}
