/// Configuración visual común de Material 3.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';

ThemeData crearTema() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: colorPrincipal),
  scaffoldBackgroundColor: colorFondo,
  // Barra superior verde con texto blanco.
  appBarTheme: const AppBarTheme(
    backgroundColor: colorPrincipal, foregroundColor: Colors.white, scrolledUnderElevation: 0,
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
  ),
  // Los títulos de las fichas salen en verde y en negrita.
  textTheme: const TextTheme(
    headlineSmall: TextStyle(color: colorPrincipal, fontWeight: FontWeight.bold),
  ),
  // Tarjetas blancas, redondeadas y con borde fino.
  cardTheme: CardThemeData(
    color: Colors.white, elevation: 0, clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.symmetric(vertical: 4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16), side: const BorderSide(color: colorBorde)),
  ),
  listTileTheme: const ListTileThemeData(iconColor: colorPrincipal),
  dividerTheme: const DividerThemeData(color: colorBorde),
  chipTheme: const ChipThemeData(
    backgroundColor: colorSuave, side: BorderSide.none,
    labelStyle: TextStyle(color: Color(0xFF1B4D37)),
  ),
  filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  )),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white, indicatorColor: colorSuave,
  ),
  navigationRailTheme: const NavigationRailThemeData(
    backgroundColor: Colors.white, indicatorColor: colorSuave,
    selectedIconTheme: IconThemeData(color: colorPrincipal),
    selectedLabelTextStyle: TextStyle(color: colorPrincipal, fontWeight: FontWeight.bold),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: Colors.white, showDragHandle: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  ),
);