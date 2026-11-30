import 'dart:convert';

import 'package:connectant_ribera/dades/repositori.dart';
import 'package:connectant_ribera/dades/servei_http.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Gràcies a la injecció, el repositori es prova amb un client HTTP fals (sense API ni Docker).
void main() {
  test('Envia només els filtres triats i transforma el JSON en serveis', () async {
    late Uri demanada;
    final client = MockClient((peticio) async {
      demanada = peticio.url;
      return http.Response(
        jsonEncode([
          {'id': 16, 'nom': 'Centre de dia', 'collectius': [], 'municipis': [], 'tipusCentre': []}
        ]),
        200,
      );
    });
    final repositori = Repositori(ServeiHttp('http://api', client: client));

    final serveis = await repositori.serveis(collectiu: 5, municipi: 47);

    expect(demanada.path, '/api/serveis');
    expect(demanada.queryParameters, {'collectiu': '5', 'municipi': '47'});   // sense «tipus»
    expect(serveis.single.nom, 'Centre de dia');
  });

  test('Una llista buida no és un error', () async {
    final client = MockClient((_) async => http.Response('[]', 200));
    final repositori = Repositori(ServeiHttp('http://api', client: client));

    expect(await repositori.serveis(collectiu: 5, municipi: 12), isEmpty);
  });

  test('Un 404 es convertix en un ErrorApi amb el missatge de l\'API', () async {
    final client = MockClient((_) async => http.Response(jsonEncode({'error': 'No existeix cap centre'}), 404));
    final repositori = Repositori(ServeiHttp('http://api', client: client));

    expect(
      () => repositori.centre(999),
      throwsA(isA<ErrorApi>().having((e) => e.codi, 'codi', 404).having((e) => e.missatge, 'missatge', 'No existeix cap centre')),
    );
  });
}
