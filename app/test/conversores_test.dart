import 'package:connectant_ribera/data/mappers/conversor_centro.dart';
import 'package:connectant_ribera/data/mappers/conversor_servicio.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Un centro sin coordenadas no tiene ubicación', () {
    final centro = ConversorCentro.desdeJson({'id': 1, 'nom': 'CEAM'});
    expect(centro.tieneUbicacion, false);
    expect(centro.contactos, isEmpty);   // La API no envía contactos en el listado
  });

  test('Un centro con coordenadas y municipio', () {
    final centro = ConversorCentro.desdeJson({
      'id': 1,
      'nom': 'CEAM',
      'latitud': 39.16,
      'longitud': -0.25,
      'municipi': {'id': 12, 'nom': 'Cullera'},
    });
    expect(centro.tieneUbicacion, true);
    expect(centro.municipio!.nombre, 'Cullera');
  });

  test('Un servicio lee sus listas y prestaciones', () {
    final servicio = ConversorServicio.desdeJson({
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
    expect(servicio.colectivos.single.nombre, 'Persones majors');
    expect(servicio.prestaciones.single.entidad.id, 3);
    expect(servicio.prestaciones.single.centros, isEmpty);   // Ubicación desconocida
    expect(servicio.tieneCentros, false);
  });

  test('Dos referencias con el mismo ID son iguales', () {
    expect(const Referencia(4, 'Sueca'), const Referencia(4, 'Sueca'));
  });
}
