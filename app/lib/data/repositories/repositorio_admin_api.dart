/// Implementación REST de la administración: /api/admin/... con el token de la sesión.
library;

import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/entities/prestacion_admin.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/data/mappers/conversor_admin.dart';
import 'package:connectant_ribera/data/mappers/conversor_centro.dart';
import 'package:connectant_ribera/data/mappers/conversor_entidad.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_servicio.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';

class RepositorioAdminApi implements RepositorioAdmin {
  final ServicioHttp _http;
  /// Devuelve el token de la sesión activa (null si no hay sesión).
  final String? Function() _token;
  RepositorioAdminApi(this._http, this._token);

  Future<dynamic> _get(String ruta) => _http.getConToken(ruta, _token());
  Future<dynamic> _enviar(String metodo, String ruta, [Object? cuerpo]) =>
      _http.enviar(metodo, ruta, cuerpo: cuerpo, token: _token());

  @override
  Future<Catalogos> obtenerCatalogos() async => ConversorAdmin.catalogos(await _http.get('/api/catalegs'));

  // ---------- centros
  @override
  Future<List<Centro>> obtenerCentros() async =>
      [for (final json in await _get('/api/admin/centres') as List) ConversorCentro.desdeJson(json)];
  @override
  Future<Centro> crearCentro(DatosCentro datos) async =>
      ConversorCentro.desdeJson(await _enviar('POST', '/api/admin/centres', ConversorAdmin.centro(datos)));
  @override
  Future<Centro> modificarCentro(int id, DatosCentro datos) async =>
      ConversorCentro.desdeJson(await _enviar('PUT', '/api/admin/centres/$id', ConversorAdmin.centro(datos)));
  @override
  Future<void> borrarCentro(int id) => _enviar('DELETE', '/api/admin/centres/$id');
  @override
  Future<Centro> activarCentro(int id, bool activo) async =>
      ConversorCentro.desdeJson(await _enviar('PUT', '/api/admin/centres/$id/actiu', {'actiu': activo}));

  // ---------- entidades
  @override
  Future<List<Entidad>> obtenerEntidades() async =>
      [for (final json in await _get('/api/admin/entitats') as List) ConversorEntidad.desdeJson(json)];
  @override
  Future<Entidad> crearEntidad(DatosEntidad datos) async =>
      ConversorEntidad.desdeJson(await _enviar('POST', '/api/admin/entitats', ConversorAdmin.entidad(datos)));
  @override
  Future<Entidad> modificarEntidad(int id, DatosEntidad datos) async =>
      ConversorEntidad.desdeJson(await _enviar('PUT', '/api/admin/entitats/$id', ConversorAdmin.entidad(datos)));
  @override
  Future<void> borrarEntidad(int id) => _enviar('DELETE', '/api/admin/entitats/$id');
  @override
  Future<Entidad> activarEntidad(int id, bool activo) async =>
      ConversorEntidad.desdeJson(await _enviar('PUT', '/api/admin/entitats/$id/actiu', {'actiu': activo}));

  // ---------- servicios (plataforma; los activos también son de lectura pública)
  @override
  Future<List<Servicio>> obtenerServicios() async =>
      [for (final json in await _get('/api/admin/serveis') as List) ConversorServicio.desdeJson(json)];
  @override
  Future<List<Servicio>> obtenerServiciosActivos() async =>
      [for (final json in await _http.get('/api/serveis') as List) ConversorServicio.desdeJson(json)];
  @override
  Future<Servicio> obtenerServicio(int id) async => ConversorServicio.desdeJson(await _get('/api/admin/serveis/$id'));
  @override
  Future<Servicio> crearServicio(DatosServicio datos) async =>
      ConversorServicio.desdeJson(await _enviar('POST', '/api/admin/serveis', ConversorAdmin.servicio(datos)));
  @override
  Future<Servicio> modificarServicio(int id, DatosServicio datos) async =>
      ConversorServicio.desdeJson(await _enviar('PUT', '/api/admin/serveis/$id', ConversorAdmin.servicio(datos)));
  @override
  Future<void> borrarServicio(int id) => _enviar('DELETE', '/api/admin/serveis/$id');
  @override
  Future<Servicio> activarServicio(int id, bool activo) async =>
      ConversorServicio.desdeJson(await _enviar('PUT', '/api/admin/serveis/$id/actiu', {'actiu': activo}));

  // ---------- vacantes
  @override
  Future<List<Vacante>> obtenerVacantesAdmin() async =>
      [for (final json in await _get('/api/admin/vacants') as List) ConversorAdmin.vacante(json)];
  @override
  Future<Vacante> crearVacante(DatosVacante datos) async =>
      ConversorAdmin.vacante(await _enviar('POST', '/api/admin/vacants', ConversorAdmin.datosVacante(datos)));
  @override
  Future<Vacante> modificarVacante(int id, DatosVacante datos) async =>
      ConversorAdmin.vacante(await _enviar('PUT', '/api/admin/vacants/$id', ConversorAdmin.datosVacante(datos)));
  @override
  Future<Vacante> activarVacante(int id, bool activo) async =>
      ConversorAdmin.vacante(await _enviar('PUT', '/api/admin/vacants/$id/actiu', {'actiu': activo}));
  @override
  Future<void> borrarVacante(int id) => _enviar('DELETE', '/api/admin/vacants/$id');

  @override
  Future<List<Referencia>> obtenerTodasEntidades() async => [
    for (final json in await _http.get('/api/entitats') as List) ConversorReferencia.desdeJson(json)
  ];
  @override
  Future<List<Referencia>> obtenerTodosCentros() async => [
    for (final json in await _http.get('/api/centres') as List) ConversorReferencia.desdeJson(json)
  ];

  // ---------- prestaciones
  @override
  Future<List<PrestacionAdmin>> obtenerPrestaciones(int entidad) async => [
    for (final json in await _get('/api/admin/entitats/$entidad/prestacions') as List)
      ConversorAdmin.prestacion(json)
  ];
  @override
  Future<PrestacionAdmin> crearPrestacion(int entidad, int servicio, List<int> centros) async =>
      ConversorAdmin.prestacion(await _enviar('POST', '/api/admin/entitats/$entidad/prestacions',
        {'serveiId': servicio, 'centreIds': centros}));
  @override
  Future<PrestacionAdmin> cambiarCentrosPrestacion(int id, List<int> centros) async =>
      ConversorAdmin.prestacion(await _enviar('PUT', '/api/admin/prestacions/$id', {'centreIds': centros}));
  @override
  Future<void> borrarPrestacion(int id) => _enviar('DELETE', '/api/admin/prestacions/$id');

  // ---------- usuarios
  @override
  Future<List<Usuario>> obtenerUsuarios() async =>
      [for (final json in await _get('/api/admin/usuaris') as List) ConversorAdmin.usuario(json)];
  @override
  Future<Usuario> crearUsuario(DatosUsuario datos) async =>
      ConversorAdmin.usuario(await _enviar('POST', '/api/admin/usuaris', ConversorAdmin.datosUsuario(datos)));
  @override
  Future<Usuario> modificarUsuario(int id, DatosUsuario datos) async =>
      ConversorAdmin.usuario(await _enviar('PUT', '/api/admin/usuaris/$id', ConversorAdmin.datosUsuario(datos)));
  @override
  Future<void> borrarUsuario(int id) => _enviar('DELETE', '/api/admin/usuaris/$id');
}
