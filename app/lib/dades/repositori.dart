import '../models.dart';
import 'servei_http.dart';

/// Repositori: l'única porta de les pantalles a les dades.
/// Rep el servei HTTP pel constructor (injecció) i transforma el JSON en entitats.
class Repositori {
  final ServeiHttp _http;

  Repositori(this._http);

  /// Centres. Tots els filtres són opcionals i es combinen a l'API.
  Future<List<Centre>> centres({int? servei, int? collectiu, int? municipi, int? tipus}) async {
    final List dades = await _http.get('/api/centres', parametres: {
      'servei': servei,
      'collectiu': collectiu,
      'municipi': municipi,
      'tipus': tipus,
    });
    return [for (final json in dades) Centre.fromJson(json)];
  }

  Future<Centre> centre(int id) async => Centre.fromJson(await _http.get('/api/centres/$id'));

  /// Serveis filtrats a l'API: per a qui (col·lectiu), on (municipi) i quin tipus de lloc.
  Future<List<Servei>> serveis({int? collectiu, int? municipi, int? tipus}) async {
    final List dades = await _http.get('/api/serveis', parametres: {
      'collectiu': collectiu,
      'municipi': municipi,
      'tipus': tipus,
    });
    return [for (final json in dades) Servei.fromJson(json)];
  }

  Future<Servei> servei(int id) async => Servei.fromJson(await _http.get('/api/serveis/$id'));

  Future<List<Entitat>> entitats() async {
    final List dades = await _http.get('/api/entitats');
    return [for (final json in dades) Entitat.fromJson(json)];
  }

  Future<Entitat> entitat(int id) async => Entitat.fromJson(await _http.get('/api/entitats/$id'));
}
