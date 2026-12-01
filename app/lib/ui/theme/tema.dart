/// Configuración visual común de Material 3, con variante de alto contraste.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';

/// Con altoContraste: fondo blanco, texto negro, verde oscuro y bordes negros gruesos.
ThemeData crearTema({bool altoContraste = false}) {
  final verde = altoContraste ? colorVerdeOscuro : colorPrincipal;
  final borde = altoContraste ? Colors.black : colorBorde;
  final suave = altoContraste ? Colors.white : colorSuave;
  final grosor = altoContraste ? 2.0 : 1.0;
  final esquema = ColorScheme.fromSeed(seedColor: colorPrincipal).copyWith(
    primary: verde, secondaryContainer: suave, outlineVariant: borde, surface: Colors.white,
    onSurface: altoContraste ? Colors.black : null,
    onSurfaceVariant: altoContraste ? Colors.black : null,
    outline: altoContraste ? Colors.black : null,
  );
  return ThemeData(
    useMaterial3: true, colorScheme: esquema,
    scaffoldBackgroundColor: altoContraste ? Colors.white : colorFondo,
    // Barra superior verde con texto blanco.
    appBarTheme: AppBarTheme(
      backgroundColor: verde, foregroundColor: Colors.white, scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
    ),
    textTheme: TextTheme(headlineSmall: TextStyle(color: verde, fontWeight: FontWeight.bold)),
    // Tarjetas blancas con borde; en alto contraste el borde es negro y más grueso.
    cardTheme: CardThemeData(
      color: Colors.white, elevation: 0, clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), side: BorderSide(color: borde, width: grosor)),
    ),
    listTileTheme: ListTileThemeData(iconColor: verde),
    dividerTheme: DividerThemeData(color: borde, thickness: grosor),
    chipTheme: ChipThemeData(
      backgroundColor: suave,
      side: altoContraste ? const BorderSide(color: Colors.black, width: 2) : BorderSide.none,
      labelStyle: TextStyle(color: altoContraste ? Colors.black : const Color(0xFF1B4D37)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: altoContraste ? 18 : 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    )),
    // En alto contraste lo seleccionado lleva relleno verde oscuro e icono blanco.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white, indicatorColor: altoContraste ? verde : colorSuave,
      iconTheme: altoContraste ? WidgetStateProperty.resolveWith((estados) => IconThemeData(
        color: estados.contains(WidgetState.selected) ? Colors.white : Colors.black)) : null,
      labelTextStyle: altoContraste
        ? const WidgetStatePropertyAll(TextStyle(color: Colors.black, fontWeight: FontWeight.bold)) : null,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.white, indicatorColor: altoContraste ? verde : colorSuave,
      selectedIconTheme: IconThemeData(color: altoContraste ? Colors.white : verde),
      unselectedIconTheme: altoContraste ? const IconThemeData(color: Colors.black) : null,
      selectedLabelTextStyle: TextStyle(color: verde, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: altoContraste ? const TextStyle(color: Colors.black) : null,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white, showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
  );
}