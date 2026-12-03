/// Configuración visual común de Material 3, con variante de alto contraste.
///
/// Reglas del sistema de diseño (iguales en todas las pantallas):
/// - Colores: verde oscuro para acciones, verde Ribera para iconos, fondo verdoso muy claro.
/// - Formas: píldora (barras y botones), tarjeta con esquinas de 16 (contenido), círculo (botones de icono).
/// - Espacios en múltiplos de 8. Botones de al menos 48 de alto.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/theme/colores.dart';

/// Con altoContraste: fondo blanco, texto negro, verde oscuro y bordes negros gruesos.
ThemeData crearTema({bool altoContraste = false}) {
  final borde = altoContraste ? Colors.black : colorBorde;
  final suave = altoContraste ? Colors.white : colorSuave;
  final secundario = altoContraste ? Colors.black : colorTextoSecundario;
  final grosor = altoContraste ? 2.0 : 1.0;
  final esquema = ColorScheme.fromSeed(seedColor: colorPrincipal).copyWith(
    primary: colorVerdeOscuro, onPrimary: Colors.white,
    secondary: altoContraste ? colorVerdeOscuro : colorPrincipal,
    secondaryContainer: suave, onSecondaryContainer: colorVerdeOscuro,
    outlineVariant: borde, surface: Colors.white,
    onSurface: altoContraste ? Colors.black : const Color(0xFF14261C),
    onSurfaceVariant: secundario,
    outline: altoContraste ? Colors.black : null,
  );
  final pildora = StadiumBorder(side: altoContraste
    ? const BorderSide(color: Colors.black, width: 2) : BorderSide.none);
  return ThemeData(
    useMaterial3: true, colorScheme: esquema,
    scaffoldBackgroundColor: altoContraste ? Colors.white : colorFondo,
    // Barra superior clara (fichas): título verde oscuro, sin franja de color.
    appBarTheme: AppBarTheme(
      backgroundColor: altoContraste ? Colors.white : colorFondo,
      foregroundColor: colorVerdeOscuro, scrolledUnderElevation: 0, elevation: 0,
      titleTextStyle: const TextStyle(color: colorVerdeOscuro, fontSize: 20, fontWeight: FontWeight.bold),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(color: esquema.onSurface, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: esquema.onSurface, fontWeight: FontWeight.bold),
    ),
    // Tarjetas blancas con borde; en alto contraste el borde es negro y más grueso.
    cardTheme: CardThemeData(
      color: Colors.white, elevation: 0, clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), side: BorderSide(color: borde, width: grosor)),
    ),
    listTileTheme: ListTileThemeData(iconColor: esquema.secondary, minVerticalPadding: 12),
    dividerTheme: DividerThemeData(color: borde, thickness: grosor),
    chipTheme: ChipThemeData(
      backgroundColor: suave,
      side: altoContraste ? const BorderSide(color: Colors.black, width: 2) : BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(color: colorVerdeOscuro, fontWeight: FontWeight.w600),
    ),
    // Botón principal: píldora verde oscuro. Secundario: píldora con borde.
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52), shape: pildora,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 52), shape: const StadiumBorder(),
      side: const BorderSide(color: colorVerdeOscuro, width: 2), foregroundColor: colorVerdeOscuro,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    )),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
      minimumSize: const Size(48, 48), foregroundColor: colorVerdeOscuro,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    )),
    // En alto contraste lo seleccionado lleva relleno verde oscuro e icono blanco.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white, indicatorColor: altoContraste ? colorVerdeOscuro : colorSuave,
      iconTheme: WidgetStateProperty.resolveWith((estados) => IconThemeData(
        color: estados.contains(WidgetState.selected)
          ? (altoContraste ? Colors.white : colorVerdeOscuro) : secundario)),
      labelTextStyle: WidgetStateProperty.resolveWith((estados) => TextStyle(
        fontSize: 13, color: estados.contains(WidgetState.selected) ? colorVerdeOscuro : secundario,
        fontWeight: estados.contains(WidgetState.selected) ? FontWeight.bold : FontWeight.normal)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.white, indicatorColor: altoContraste ? colorVerdeOscuro : colorSuave,
      selectedIconTheme: IconThemeData(color: altoContraste ? Colors.white : colorVerdeOscuro),
      unselectedIconTheme: IconThemeData(color: secundario),
      selectedLabelTextStyle: const TextStyle(color: colorVerdeOscuro, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: secundario),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white, showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
  );
}
