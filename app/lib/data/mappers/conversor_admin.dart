/// Convierte el JSON de las rutas de cuenta y administración en entidades,
/// y los datos de los formularios en el JSON que espera la API.
library;

import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/prestacion_admin.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/data/mappers/conversor_json.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';

class ConversorAdmin {
  static Usuario usuario(Map<String, dynamic> json) => Usuario(
    id: json['id'],
    nombre: json['nom'],
    correo: json['correu'],
    rol: Rol.desdeCodigo(json['rol']),
    municipio: referenciaOpcional(json['municipi']),
    entidad: referenciaOpcional(json['entitat']),
    activo: json['actiu'] ?? true,
  );

  static Sesion sesion(Map<String, dynamic> json) =>
      Sesion(json['token'], usuario(json['usuari'] as Map<String, dynamic>));

  static Catalogos catalogos(Map<String, dynamic> json) => Catalogos(
    municipios: listaDesdeJson(json['municipis'], ConversorReferencia.desdeJson),
    tiposCentro: listaDesdeJson(json['tipusCentre'], ConversorReferencia.desdeJson),
    formasJuridicas: listaDesdeJson(json['formesJuridiques'], ConversorReferencia.desdeJson),
    colectivos: listaDesdeJson(json['collectius'], ConversorReferencia.desdeJson),
    categoriasEmpleo: listaDesdeJson(json['categoriesOcupacio'], ConversorReferencia.desdeJson),
  );

  static Vacante vacante(Map<String, dynamic> json) => Vacante(
    id: json['id'],
    titulo: json['titol'],
    descripcion: json['descripcio'],
    categoria: ConversorReferencia.desdeJson(json['categoria']),
    municipio: ConversorReferencia.desdeJson(json['municipi']),
    entidad: referenciaOpcional(json['entitat']),
    centro: referenciaOpcional(json['centre']),
    plazas: json['places'],
    contacto: json['contacte'],
    fechaLimite: json['dataLimit'],
    activo: json['actiu'] ?? true,
  );

  static Map<String, dynamic> datosVacante(DatosVacante d) => {
    'titol': d.titulo, 'descripcio': d.descripcion, 'categoriaId': d.categoria, 'municipiId': d.municipio,
    'centreId': d.centro, 'places': d.plazas, 'contacte': d.contacto, 'dataLimit': d.fechaLimite,
  };

  static PrestacionAdmin prestacion(Map<String, dynamic> json) => PrestacionAdmin(
    id: json['id'],
    servicio: ConversorReferencia.desdeJson(json['servei']),
    entidad: ConversorReferencia.desdeJson(json['entitat']),
    centros: listaDesdeJson(json['centres'], ConversorReferencia.desdeJson),
  );

  // ---------- formularios → JSON (los nombres de campo son los del contrato de la API)

  static Map<String, dynamic> centro(DatosCentro d) => {
    'nom': d.nombre, 'tipusId': d.tipo, 'titularId': d.titular, 'gestorId': d.gestor,
    'adreca': d.direccion, 'municipiId': d.municipio, 'codiPostal': d.codigoPostal,
    'latitud': d.latitud, 'longitud': d.longitud,
  };

  static Map<String, dynamic> entidad(DatosEntidad d) => {
    'nom': d.nombre, 'formaJuridicaId': d.formaJuridica, 'sector': d.sector,
    'adreca': d.direccion, 'municipiId': d.municipio, 'codiPostal': d.codigoPostal,
  };

  static Map<String, dynamic> servicio(DatosServicio d) => {
    'nom': d.nombre, 'descripcio': d.descripcion, 'viaAcces': d.viaAcceso,
    'cobertura': d.cobertura, 'observacions': d.observaciones, 'collectiuIds': d.colectivos,
  };

  static Map<String, dynamic> datosUsuario(DatosUsuario d) => {
    'nom': d.nombre, 'correu': d.correo, 'contrasenya': d.contrasena, 'rol': d.rol.codigo,
    'municipiId': d.municipio, 'entitatId': d.entidad, 'actiu': d.activo,
  };
}
