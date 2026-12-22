/// Configura MaterialApp, el tema, la localización y la pantalla inicial.
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:connectant_ribera/config/configuracion_contraste.dart';
import 'package:connectant_ribera/config/configuracion_idioma.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
import 'package:connectant_ribera/ui/navigation/navegacion.dart';
import 'package:connectant_ribera/ui/theme/tema.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class App extends StatelessWidget {
  final Navegacion navegacion;
  const App({super.key, required this.navegacion});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([altoContraste, idioma, tamanoLetra]),
    // Al cambiar una opción de accesibilidad se reconstruye la app con el valor nuevo.
    builder: (context, _) => MaterialApp(
      title: 'Connectant la Ribera', debugShowCheckedModeBanner: false,
      theme: crearTema(altoContraste: altoContraste.value),
      locale: idioma.value, supportedLocales: Textos.idiomas,
      localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
      // El tamaño de letra se aplica aquí, por encima de todas las pantallas y hojas.
      builder: (context, hijo) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: escalarLetra(MediaQuery.textScalerOf(context), tamanoLetra.value)),
        child: hijo!),
      // La navegación monta las pestañas y proporciona sus dependencias.
      home: navegacion.inicio(),
    ),
  );
}
