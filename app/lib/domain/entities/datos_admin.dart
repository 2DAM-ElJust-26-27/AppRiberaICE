/// Datos que envían los formularios de administración (crear o modificar).
/// Un campo null significa «vacío».
library;

import 'package:connectant_ribera/domain/entities/rol.dart';

class DatosCentro {
  final String nombre;
  final int? tipo;
  final int? titular;
  final int? gestor;
  final String? direccion;
  final int? municipio;
  final String? codigoPostal;
  final double? latitud;
  final double? longitud;
  const DatosCentro({required this.nombre, this.tipo, this.titular, this.gestor, this.direccion,
    this.municipio, this.codigoPostal, this.latitud, this.longitud});
}

class DatosEntidad {
  final String nombre;
  final int? formaJuridica;
  final String? sector;
  final String? direccion;
  final int? municipio;
  final String? codigoPostal;
  const DatosEntidad({required this.nombre, this.formaJuridica, this.sector, this.direccion,
    this.municipio, this.codigoPostal});
}

class DatosServicio {
  final String nombre;
  final String? descripcion;
  final String? viaAcceso;
  final String? cobertura;
  final String? observaciones;
  final List<int> colectivos;
  const DatosServicio({required this.nombre, this.descripcion, this.viaAcceso, this.cobertura,
    this.observaciones, this.colectivos = const []});
}

class DatosUsuario {
  final String nombre;
  final String correo;
  /// Al modificar, null o vacía = no se cambia.
  final String? contrasena;
  final Rol rol;
  final int? municipio;
  final int? entidad;
  final bool activo;
  const DatosUsuario({required this.nombre, required this.correo, this.contrasena, required this.rol,
    this.municipio, this.entidad, this.activo = true});
}

class DatosVacante {
  final String titulo;
  final String? descripcion;
  final int categoria;
  /// El ayuntamiento no lo envía (siempre es el suyo); la entidad lo elige o lo toma del centro.
  final int? municipio;
  final int? centro;
  final int? plazas;
  final String? contacto;
  /// AAAA-MM-DD
  final String? fechaLimite;
  const DatosVacante({required this.titulo, this.descripcion, required this.categoria, this.municipio,
    this.centro, this.plazas, this.contacto, this.fechaLimite});
}
