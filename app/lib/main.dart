/// Punto de entrada y composición de dependencias.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/config/configuracion_api.dart';
import 'package:connectant_ribera/config/configuracion_idioma.dart';
import 'package:connectant_ribera/data/services/servicio_http.dart';
import 'package:connectant_ribera/data/repositories/repositorio_centros_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_servicios_api.dart';
import 'package:connectant_ribera/data/repositories/repositorio_entidades_api.dart';
import 'package:connectant_ribera/ui/navigation/navegacion.dart';
import 'package:connectant_ribera/ui/app.dart';

void main() {
  // Se comparte un único servicio HTTP entre los tres repositorios REST.
  final http = ServicioHttp(urlApi);
  final navegacion = Navegacion(
    centros: RepositorioCentrosApi(http),
    servicios: RepositorioServiciosApi(http),
    entidades: RepositorioEntidadesApi(http),
  );
  // Inyecta los repositorios por constructor y arranca la aplicación.
  runApp(App(navegacion: navegacion, idioma: Locale(idioma == 'es' ? 'es' : 'ca')));
}
