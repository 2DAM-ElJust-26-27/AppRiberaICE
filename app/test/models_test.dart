import 'package:connectant_ribera/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Un centre sense coordenades no té ubicació', () {
    final centre = Centre.fromJson({'id': 1, 'nom': 'CEAM'});
    expect(centre.teUbicacio, false);
    expect(centre.contactes, isEmpty);   // a la llista l'API no envia contactes
  });

  test('Un centre amb coordenades i municipi', () {
    final centre = Centre.fromJson({
      'id': 1,
      'nom': 'CEAM',
      'latitud': 39.16,
      'longitud': -0.25,
      'municipi': {'id': 12, 'nom': 'Cullera'},
    });
    expect(centre.teUbicacio, true);
    expect(centre.municipi!.nom, 'Cullera');
  });

  test('Un servei llig les seues llistes i prestacions', () {
    final servei = Servei.fromJson({
      'id': 2,
      'nom': 'Ajuda a domicili',
      'collectius': [
        {'id': 1, 'nom': 'Persones majors'}
      ],
      'prestacions': [
        {
          'entitat': {'id': 3, 'nom': 'Ajuntament de Cullera'},
          'centres': [],
        }
      ],
    });
    expect(servei.collectius.single.nom, 'Persones majors');
    expect(servei.prestacions.single.entitat.id, 3);
    expect(servei.prestacions.single.centres, isEmpty);   // ubicació desconeguda
    expect(servei.teCentres, false);
  });

  test('Dues referències al mateix id són iguals', () {
    expect(const Referencia(4, 'Sueca'), const Referencia(4, 'Sueca'));
  });
}
