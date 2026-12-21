import 'dart:convert';

import 'package:connectant_ribera/data/errors/error_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_admin_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_cuenta_api.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Cuenta y administración con un cliente HTTP simulado (sin API ni Docker).
void main() {
  final sesionJson = {
    'token': 'abc',
    'usuari': {'id': 2, 'nom': 'Sueca', 'correu': 'a@b.c', 'rol': 'ADMIN_AJUNTAMENT',
      'municipi': {'id': 40, 'nom': 'Sueca'}, 'actiu': true},
  };

  test('El login guarda la sesión con el rol y el municipio', () async {
    final cliente = MockClient((peticion) async {
      expect(peticion.method, 'POST');
      expect(peticion.url.path, '/api/auth/login');
      expect(jsonDecode(peticion.body), {'correu': 'a@b.c', 'contrasenya': 'secreta123'});
      return http.Response(jsonEncode(sesionJson), 200);
    });
    final sesion = GestorSesion(RepositorioCuentaApi(ServicioHttp('http://api', cliente: cliente)));

    await sesion.entrar(' a@b.c ', 'secreta123');

    expect(sesion.token, 'abc');
    expect(sesion.usuario!.rol, Rol.adminAyuntamiento);
    expect(sesion.usuario!.municipio!.nombre, 'Sueca');
    expect(sesion.tieneRol({Rol.adminPlataforma}), isFalse);
    sesion.salir();
    expect(sesion.usuario, isNull);
  });

  test('Las peticiones de administración llevan el token', () async {
    late http.BaseRequest enviada;
    final cliente = MockClient((peticion) async {
      enviada = peticion;
      return http.Response(jsonEncode({'id': 7, 'nom': 'Centre nou'}), 201);
    });
    final repositorio = RepositorioAdminApi(ServicioHttp('http://api', cliente: cliente), () => 'abc');

    final centro = await repositorio.crearCentro(const DatosCentro(nombre: 'Centre nou'));

    expect(enviada.url.path, '/api/admin/centres');
    expect(enviada.headers['Authorization'], 'Bearer abc');
    expect(centro.id, 7);
  });

  test('Un 401 marca la sesión como caducada y un 403 no', () async {
    // Como la API real, el cuerpo va en UTF-8 (sin la cabecera, MockClient lo codificaría en Latin-1).
    const utf8Json = {'content-type': 'application/json; charset=utf-8'};
    final cliente = MockClient((peticion) async => peticion.url.path.endsWith('usuaris')
      ? http.Response(jsonEncode({'error': 'El teu rol no permet fer això'}), 403, headers: utf8Json)
      : http.Response(jsonEncode({'error': 'Cal iniciar sessió'}), 401, headers: utf8Json));
    final repositorio = RepositorioAdminApi(ServicioHttp('http://api', cliente: cliente), () => null);

    await expectLater(repositorio.obtenerCentros(),
      throwsA(isA<ErrorApi>().having((e) => e.sesionCaducada, 'caducada', isTrue)));
    await expectLater(repositorio.obtenerUsuarios(),
      throwsA(isA<ErrorApi>().having((e) => e.sesionCaducada, 'caducada', isFalse)));
  });

  test('Un 204 sin cuerpo no es un error', () async {
    final cliente = MockClient((_) async => http.Response('', 204));
    final repositorio = RepositorioAdminApi(ServicioHttp('http://api', cliente: cliente), () => 'abc');
    await repositorio.borrarCentro(3);
  });
}
