/// Contrato de las pantallas de administración. Cada método usa la sesión activa;
/// la API decide qué puede ver y cambiar cada rol.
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

abstract class RepositorioAdmin {
  Future<Catalogos> obtenerCatalogos();

  /// Solo los centros que el usuario puede gestionar.
  Future<List<Centro>> obtenerCentros();
  Future<Centro> crearCentro(DatosCentro datos);
  Future<Centro> modificarCentro(int id, DatosCentro datos);
  Future<void> borrarCentro(int id);
  /// Desactivado: no sale en el mapa ni en Kevin, pero no se borra.
  Future<Centro> activarCentro(int id, bool activo);

  /// Plataforma: todas. Entidad: solo la suya.
  Future<List<Entidad>> obtenerEntidades();
  Future<Entidad> crearEntidad(DatosEntidad datos);
  Future<Entidad> modificarEntidad(int id, DatosEntidad datos);
  Future<void> borrarEntidad(int id);
  Future<Entidad> activarEntidad(int id, bool activo);

  /// Catálogo completo de servicios, también los desactivados (plataforma).
  Future<List<Servicio>> obtenerServicios();
  /// Solo los activos (lectura pública), para elegir qué presta una entidad.
  Future<List<Servicio>> obtenerServiciosActivos();
  Future<Servicio> obtenerServicio(int id);
  Future<Servicio> crearServicio(DatosServicio datos);
  Future<Servicio> modificarServicio(int id, DatosServicio datos);
  Future<void> borrarServicio(int id);
  Future<Servicio> activarServicio(int id, bool activo);

  /// Vacantes que puede gestionar el usuario (ayuntamiento: las suyas; entidad: las de su entidad).
  Future<List<Vacante>> obtenerVacantesAdmin();
  Future<Vacante> crearVacante(DatosVacante datos);
  Future<Vacante> modificarVacante(int id, DatosVacante datos);
  Future<Vacante> activarVacante(int id, bool activo);
  Future<void> borrarVacante(int id);

  /// Listas públicas completas, para elegir titular, gestor o centros en los formularios.
  Future<List<Referencia>> obtenerTodasEntidades();
  Future<List<Referencia>> obtenerTodosCentros();

  Future<List<PrestacionAdmin>> obtenerPrestaciones(int entidad);
  Future<PrestacionAdmin> crearPrestacion(int entidad, int servicio, List<int> centros);
  Future<PrestacionAdmin> cambiarCentrosPrestacion(int id, List<int> centros);
  Future<void> borrarPrestacion(int id);

  Future<List<Usuario>> obtenerUsuarios();
  Future<Usuario> crearUsuario(DatosUsuario datos);
  Future<Usuario> modificarUsuario(int id, DatosUsuario datos);
  Future<void> borrarUsuario(int id);
}
