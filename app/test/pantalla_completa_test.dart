// iPhone a pantalla completa: el mapa llega a los bordes y los botones no quedan
// debajo de la isla (59) ni de la barra de inicio (34).

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/pantalla_centros.dart';
import 'package:connectant_ribera/ui/widgets/asistente/barra_kevin.dart';
import 'package:connectant_ribera/ui/widgets/centros/atribucion_mapa.dart';
import 'package:connectant_ribera/ui/widgets/centros/mapa_centros.dart';

class _Centros implements RepositorioCentros {
  @override
  Future<List<Centro>> obtenerCentros({int? servicio, int? colectivo, int? municipio, int? tipo}) async => [];
  @override
  Future<Centro> obtenerCentro(int id) async => Centro(id: id, nombre: 'Centre de dia');
}

class _Servicios implements RepositorioServicios {
  @override
  Future<List<Servicio>> obtenerServicios({int? colectivo, int? municipio, int? tipo}) async => [];
  @override
  Future<Servicio> obtenerServicio(int id) async => Servicio(id: id, nombre: 'Ajuda a domicili');
}

Future<void> _abrir(WidgetTester tester, Widget inicio) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ca'),
    supportedLocales: Textos.idiomas,
    localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
    home: inicio,
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('El mapa ocupa toda la pantalla y los botones respetan los bordes', (tester) async {
    await _abrir(tester, PantallaCentros(repositorioCentros: _Centros(), repositorioServicios: _Servicios(),
      abrirCentro: (_, __) {}, abrirServicio: (_, __) {}));
    expect(tester.getRect(find.byType(MapaCentros)), const Rect.fromLTWH(0, 0, 402, 874));
    expect(tester.getRect(find.byType(BarraKevin)).top, greaterThanOrEqualTo(59));
    expect(tester.getRect(find.byType(AtribucionMapa)).bottom, lessThanOrEqualTo(874 - 34));
    expect(tester.getRect(find.byIcon(Icons.remove)).bottom, lessThanOrEqualTo(874 - 34));
  });

  testWidgets('Las demás pantallas dejan libre la barra de inicio', (tester) async {
    await _abrir(tester, Builder(builder: (context) => TextButton(
      onPressed: () => abrirPantalla(context, const Scaffold(body: SizedBox.expand(key: Key('cuerpo')))),
      child: const Text('abrir'))));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('cuerpo'))).bottom, 874 - 34);
  });
}
