// Opciones de accesibilidad (tamaño de letra, idioma y alto contraste), sin API ni Docker.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connectant_ribera/config/configuracion_contraste.dart';
import 'package:connectant_ribera/config/configuracion_idioma.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_cuenta.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';
import 'package:connectant_ribera/ui/app.dart';
import 'package:connectant_ribera/ui/navigation/navegacion.dart';
import 'package:connectant_ribera/ui/navigation/navegacion_admin.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';

class _Centros implements RepositorioCentros {
  @override
  Future<List<Centro>> obtenerCentros({int? servicio, int? colectivo, int? municipio, int? tipo}) async =>
      [Centro(id: 1, nombre: 'Centre de dia')];
  @override
  Future<Centro> obtenerCentro(int id) async => Centro(id: id, nombre: 'Centre de dia');
}

class _Servicios implements RepositorioServicios {
  @override
  Future<List<Servicio>> obtenerServicios({int? colectivo, int? municipio, int? tipo}) async => [];
  @override
  Future<Servicio> obtenerServicio(int id) async => Servicio(id: id, nombre: 'Ajuda a domicili');
}

// Estos no se usan en la prueba: si la app los llamara, fallaría.
class _Entidades extends Fake implements RepositorioEntidades {}
class _Vacantes extends Fake implements RepositorioVacantes {}
class _Cuenta extends Fake implements RepositorioCuenta {}
class _Admin extends Fake implements RepositorioAdmin {}

Widget _app() => App(navegacion: Navegacion(
  centros: _Centros(), servicios: _Servicios(), entidades: _Entidades(), vacantes: _Vacantes(),
  admin: NavegacionAdmin(sesion: GestorSesion(_Cuenta()), repositorio: _Admin())));

/// Abre la app y la hoja de accesibilidad.
Future<void> _abrirHoja(WidgetTester tester) async {
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.accessibility_new));
  await tester.pumpAndSettle();
}

Future<void> _pulsar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  // Las opciones son globales: cada prueba empieza con los valores iniciales.
  setUp(() {
    altoContraste.value = false;
    tamanoLetra.value = TamanoLetra.normal;
    idioma.value = const Locale('ca');
  });

  testWidgets('«Molt gran» amplía la letra de toda la app', (tester) async {
    await _abrirHoja(tester);
    double escala() => MediaQuery.textScalerOf(tester.element(find.text('Mida de la lletra'))).scale(10);
    expect(escala(), 10);

    await _pulsar(tester, 'Molt gran');
    expect(escala(), 15);
    // La pantalla del mapa, debajo de la hoja, también cambia.
    expect(MediaQuery.textScalerOf(tester.element(find.text('Què necessites? Pregunta a Kevin'))).scale(10), 15);

    await _pulsar(tester, 'Normal');
    expect(escala(), 10);
  });

  testWidgets('«Castellano» traduce la hoja y la pantalla, y se puede volver', (tester) async {
    await _abrirHoja(tester);
    await _pulsar(tester, 'Castellano');
    expect(find.text('Tamaño de letra'), findsOneWidget);
    expect(find.text('¿Qué necesitas? Pregunta a Kevin'), findsOneWidget);
    expect(find.text('Mida de la lletra'), findsNothing);

    await _pulsar(tester, 'Valencià');
    expect(find.text('Mida de la lletra'), findsOneWidget);
  });

  testWidgets('Las tres opciones funcionan a la vez', (tester) async {
    await _abrirHoja(tester);
    await _pulsar(tester, 'Alt contrast');
    await _pulsar(tester, 'Gran');
    await _pulsar(tester, 'Castellano');
    final contexto = tester.element(find.text('Alto contraste'));
    expect(Theme.of(contexto).colorScheme.onSurface, Colors.black);
    expect(MediaQuery.textScalerOf(contexto).scale(10), 12.5);
  });

  test('El tamaño elegido se suma al del sistema, sin pasarse ni reducirlo', () {
    double escala(double sistema, TamanoLetra tamano) =>
        escalarLetra(TextScaler.linear(sistema), tamano).scale(10);
    expect(escala(1.2, TamanoLetra.normal), closeTo(12, 0.01));
    expect(escala(1.2, TamanoLetra.muyGrande), closeTo(18, 0.01));
    expect(escala(1.6, TamanoLetra.muyGrande), closeTo(20, 0.01));
    expect(escala(3, TamanoLetra.grande), closeTo(30, 0.01));
  });
}
