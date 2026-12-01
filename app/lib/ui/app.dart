/// Configura MaterialApp, el tema, la localización y la pantalla inicial.
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:connectant_ribera/ui/navigation/navegacion.dart';
import 'package:connectant_ribera/ui/theme/tema.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class App extends StatelessWidget {
  final Navegacion navegacion;
  final Locale idioma;
  const App({super.key, required this.navegacion, this.idioma = const Locale('ca')});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Connectant la Ribera', debugShowCheckedModeBanner: false,
    theme: crearTema(), locale: idioma, supportedLocales: Textos.idiomas,
    localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
    // La navegación monta las pestañas y proporciona sus dependencias.
    home: navegacion.inicio(),
  );
}
