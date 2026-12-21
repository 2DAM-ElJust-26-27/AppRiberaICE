/// Punto de entrada y composición de dependencias.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_api.dart';
import 'package:connectant_ribera/config/configuracion_idioma.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';
import 'package:connectant_ribera/data/repositories/repositorio_centros_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_servicios_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_entidades_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_cuenta_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_admin_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_vacantes_api.dart';
import 'package:connectant_ribera/ui/navigation/navegacion_admin.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/navigation/navegacion.dart';
import 'package:connectant_ribera/ui/app.dart';

void main() {
  // Se comparte un único servicio HTTP entre los tres repositorios REST.
  final http = ServicioHttp(urlApi);
  // La sesión (en memoria) la comparten el botón de la cuenta y las pantallas de administración.
  final sesion = GestorSesion(RepositorioCuentaApi(http));
  final navegacion = Navegacion(
    centros: RepositorioCentrosApi(http),
    servicios: RepositorioServiciosApi(http),
    entidades: RepositorioEntidadesApi(http),
    // El repositorio de administración pide el token a la sesión en cada petición.
    admin: NavegacionAdmin(sesion: sesion, repositorio: RepositorioAdminApi(http, () => sesion.token)),
    vacantes: RepositorioVacantesApi(http, () => sesion.token),
  );
  // Inyecta los repositorios por constructor y arranca la aplicación.
  runApp(App(navegacion: navegacion, idioma: Locale(idioma == 'es' ? 'es' : 'ca')));
}
