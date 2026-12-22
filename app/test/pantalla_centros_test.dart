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
import 'package:connectant_ribera/ui/widgets/asistente/barra_kevin.dart';
import 'package:connectant_ribera/ui/widgets/asistente/panel_kevin.dart';
import 'package:connectant_ribera/ui/widgets/centros/atribucion_mapa.dart';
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

Future<void> _abrir(WidgetTester tester, Size tamano, {double escala = 1, double bordeInferior = 0}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: bordeInferior);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ca'),
    supportedLocales: Textos.idiomas,
    localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
    builder: (context, hijo) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(escala)), child: hijo!),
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

  for (final (nombre, tamano, escala) in [
    ('letra normal', const Size(390, 844), 1.0),
    ('letra muy grande', const Size(320, 640), 1.5),
  ]) {
    testWidgets('En el móvil la barra entera va abajo y no tapa el zoom ni el crédito ($nombre)', (tester) async {
      await _abrir(tester, tamano, escala: escala, bordeInferior: 34);
      final barra = tester.getRect(find.byType(BarraKevin));
      expect(barra.bottom, tamano.height - 34 - 12);
      // Kevin y accesibilidad van dentro, sin ningún botón aparte.
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(barra.contains(tester.getCenter(find.byIcon(Icons.accessibility_new))), isTrue);
      if (escala == 1) expect(barra.contains(tester.getCenter(_kevin)), isTrue);

      final credito = tester.getRect(find.byType(AtribucionMapa));
      expect(credito.bottom, lessThan(barra.top));
      expect(tester.getRect(find.widgetWithIcon(IconButton, Icons.remove)).bottom, lessThanOrEqualTo(credito.top));
    });
  }

  testWidgets('En el móvil el panel se despliega hacia arriba y se recoge', (tester) async {
    await _abrir(tester, const Size(390, 844));
    final cerrada = tester.getRect(find.byType(BarraKevin));
    await tester.tap(_kevin.first);
    await tester.pumpAndSettle();
    final abierta = tester.getRect(find.byType(BarraKevin));
    expect(abierta.bottom, cerrada.bottom);
    expect(abierta.top, lessThan(cerrada.top));
    expect(tester.getRect(find.byType(PanelKevin)).bottom, lessThanOrEqualTo(cerrada.top));

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(BarraKevin)), cerrada);
  });

  testWidgets('En el PC Kevin sigue en la barra de arriba', (tester) async {
    await _abrir(tester, const Size(1280, 800));
    expect(_kevin, findsOneWidget);
    expect(tester.getCenter(_kevin).dy, lessThan(80));
  });

  testWidgets('Si el mapa falla se llega a la lista y se puede volver al mapa', (tester) async {
    await _abrir(tester, const Size(390, 844));
    tester.widget<MapaCentros>(find.byType(MapaCentros)).alVerLista();
    await tester.pumpAndSettle();
    expect(find.text('Centre de dia'), findsOneWidget);
    // La barra no tapa la píldora.
    expect(tester.getRect(find.byType(BarraKevin))
      .overlaps(tester.getRect(find.widgetWithText(FilledButton, 'Veure el mapa'))), isFalse);

    await tester.tap(find.text('Veure el mapa'));
    await tester.pumpAndSettle();
    expect(find.byType(MapaCentros), findsOneWidget);
  });
}
