/// Coordina los estados de carga, error y datos de FutureBuilder.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';

/// Espera al Future del repositorio y delega la representación de cada estado.
Widget cargaDatos<T>(Future<T> futuro, Widget Function(T datos) construir) {
  return FutureBuilder<T>(
    future: futuro,
    builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (!snapshot.hasData) return const IndicadorCarga();
      // El consumidor decide cómo mostrar los datos recibidos.
      return construir(snapshot.data as T);
    },
  );
}
