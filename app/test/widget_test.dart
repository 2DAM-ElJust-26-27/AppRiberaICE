// Pantallas protegidas por rol, sin API ni Docker: la sesión se pone a mano.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_cuenta.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';

/// Cuenta falsa: «entrar» siempre devuelve un admin de ayuntamiento.
class _CuentaFalsa implements RepositorioCuenta {
  @override
  Future<Sesion> iniciarSesion(String correo, String contrasena) async => _sesion(Rol.adminAyuntamiento);
  @override
  Future<Sesion> registrarse(String nombre, String correo, String contrasena) async =>
      _sesion(Rol.buscadorOcupacion);
  @override
  Future<Usuario> yo(String token) async => _sesion(Rol.adminAyuntamiento).usuario;
  @override
  Future<void> cambiarContrasena(String token, String actual, String nueva) async {}
}

Sesion _sesion(Rol rol) => Sesion('token', Usuario(id: 1, nombre: 'Prova', correo: 'prova@ribera.local', rol: rol,
  municipio: rol == Rol.adminAyuntamiento ? const Referencia(47, 'Sueca') : null));

/// La pantalla de centros de administración, sustituida por un texto.
Widget _app(GestorSesion sesion) => MaterialApp(
  locale: const Locale('ca'),
  supportedLocales: Textos.idiomas,
  localizationsDelegates: const [Textos.delegado, ...GlobalMaterialLocalizations.delegates],
  home: PantallaProtegida(sesion: sesion, roles: rolesCentros,
    construir: (context, usuario) => Text('Centres de ${usuario.municipio!.nombre}')),
);

void main() {
  testWidgets('Sin sesión pide iniciar sesión y, al entrar, muestra la pantalla', (tester) async {
    final sesion = GestorSesion(_CuentaFalsa());
    await tester.pumpWidget(_app(sesion));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sessió'), findsOneWidget);
    expect(find.text('Centres de Sueca'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'ajuntament@ribera.local');
    await tester.enterText(find.byType(TextFormField).at(1), 'ribera1234');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Centres de Sueca'), findsOneWidget);
  });

  testWidgets('Un buscador de empleo no entra en la administración', (tester) async {
    final sesion = GestorSesion(_CuentaFalsa())..actual.value = _sesion(Rol.buscadorOcupacion);
    await tester.pumpWidget(_app(sesion));
    await tester.pumpAndSettle();

    expect(find.text('Sense permís'), findsOneWidget);
    expect(find.text('Centres de Sueca'), findsNothing);
  });

  testWidgets('Al cerrar la sesión vuelve a pedirla', (tester) async {
    final sesion = GestorSesion(_CuentaFalsa())..actual.value = _sesion(Rol.adminAyuntamiento);
    await tester.pumpWidget(_app(sesion));
    await tester.pumpAndSettle();
    expect(find.text('Centres de Sueca'), findsOneWidget);

    sesion.salir();
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sessió'), findsOneWidget);
  });
}
