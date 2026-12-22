// Pantalla del mapa: dónde está Kevin en el móvil y en el PC, sin API ni Docker.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/screens/pantalla_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/mapa_centros.dart';

class _Centros implements RepositorioCentros {
  @override
  Future<List<Centro>> obtenerCentros({int? servicio, int? colectivo, int? municipio, int? tipo}) async =>
      [Centro(id: 1, nombre: 'Centre de dia')]; // sin coordenadas
  @override
  Future<Centro> obtenerCentro(int id) async => Centro(id: id, nombre: 'Centre de dia');
}

class _Servicios implements RepositorioServicios {
  @override
  Future<List<Servicio>> obtenerServicios({int? colectivo, int? municipio, int? tipo}) async => [];
  @override
  Future<Servicio> obtenerServicio(int id) async => Servicio(id: id, nombre: 'Ajuda a domicili');
}

Future<void> _abrir(WidgetTester tester, Size tamano) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ca'),
    supportedLocales: Textos.idiomas,
    localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
    home: PantallaCentros(repositorioCentros: _Centros(), repositorioServicios: _Servicios(),
      abrirCentro: (contexto, id) {}, abrirServicio: (contexto, id) {}),
  ));
  await tester.pump();
  await tester.pump();
}

final _kevin = find.byIcon(Icons.support_agent);

void main() {
  for (final (nombre, tamano) in [('móvil', const Size(390, 844)), ('PC', const Size(1280, 800))]) {
    testWidgets('En $nombre no salen el aviso de centros sin ubicación ni «Veure la llista»', (tester) async {
      await _abrir(tester, tamano);
      expect(find.byType(ActionChip), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Veure la llista'), findsNothing);
    });
  }

  testWidgets('En el móvil Kevin flota abajo a la izquierda y abre el panel', (tester) async {
    await _abrir(tester, const Size(390, 844));
    expect(_kevin, findsOneWidget);
    final boton = tester.getRect(find.byType(FloatingActionButton));
    expect(boton.left, 16);
    expect(boton.bottom, 844 - 16);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.expand_less), findsOneWidget);

    // Al cerrar el panel desde la barra, el botón vuelve.
    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('En el PC Kevin sigue en la barra de arriba', (tester) async {
    await _abrir(tester, const Size(1280, 800));
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(_kevin, findsOneWidget);
    expect(tester.getCenter(_kevin).dy, lessThan(80));
  });

  testWidgets('Si el mapa falla se llega a la lista y se puede volver al mapa', (tester) async {
    await _abrir(tester, const Size(390, 844));
    tester.widget<MapaCentros>(find.byType(MapaCentros)).alVerLista();
    await tester.pumpAndSettle();
    expect(find.text('Centre de dia'), findsOneWidget);
    // Kevin no tapa la píldora.
    expect(tester.getRect(find.byType(FloatingActionButton))
      .overlaps(tester.getRect(find.widgetWithText(FilledButton, 'Veure el mapa'))), isFalse);

    await tester.tap(find.text('Veure el mapa'));
    await tester.pumpAndSettle();
    expect(find.byType(MapaCentros), findsOneWidget);
  });
}
