import 'dart:convert';

import 'package:connectant_ribera/data/repositories/repositorio_centros_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_servicios_api.dart';
import 'package:connectant_ribera/data/errors/error_api.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// La inyección permite probar el repositorio con un cliente HTTP simulado (sin API ni Docker).
void main() {
  test('Envía solo los filtros elegidos y transforma el JSON en servicios', () async {
    late Uri solicitada;
    final cliente = MockClient((peticion) async {
      solicitada = peticion.url;
      return http.Response(
        jsonEncode([
          {'id': 16, 'nom': 'Centre de dia', 'collectius': [], 'municipis': [], 'tipusCentre': []}
        ]),
        200,
      );
    });
    final repositorio = RepositorioServiciosApi(ServicioHttp('http://api', cliente: cliente));

    final servicios = await repositorio.obtenerServicios(colectivo: 5, municipio: 47);

    expect(solicitada.path, '/api/serveis');
    expect(solicitada.queryParameters, {'collectiu': '5', 'municipi': '47'});   // Sin «tipus»
    expect(servicios.single.nombre, 'Centre de dia');
  });

  test('Una lista vacía no es un error', () async {
    final cliente = MockClient((_) async => http.Response('[]', 200));
    final repositorio = RepositorioServiciosApi(ServicioHttp('http://api', cliente: cliente));

    expect(await repositorio.obtenerServicios(colectivo: 5, municipio: 12), isEmpty);
  });

  test('Un 404 se convierte en ErrorApi con el mensaje de la API', () async {
    final cliente = MockClient((_) async => http.Response(jsonEncode({'error': 'No existeix cap centre'}), 404));
    final repositorio = RepositorioCentrosApi(ServicioHttp('http://api', cliente: cliente));

    expect(
      () => repositorio.obtenerCentro(999),
      throwsA(isA<ErrorApi>().having((e) => e.codigo, 'codigo', 404).having((e) => e.mensaje, 'mensaje', 'No existeix cap centre')),
    );
  });
}
