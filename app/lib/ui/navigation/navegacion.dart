/// Centraliza la creación de pantallas y sus rutas; evita importaciones circulares.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/navigation/navegacion_admin.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_cuenta.dart';
import 'package:connectant_ribera/ui/screens/pantalla_centros.dart';
import 'package:connectant_ribera/ui/screens/ficha_centro.dart';
import 'package:connectant_ribera/ui/screens/ficha_entidad.dart';
import 'package:connectant_ribera/ui/screens/ficha_servicio.dart';
import 'package:connectant_ribera/ui/screens/ficha_vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';

class Navegacion {
  final RepositorioCentros centros;
  final RepositorioServicios servicios;
  final RepositorioEntidades entidades;
  /// Cuenta y administración (botón de la barra de arriba).
  final NavegacionAdmin admin;
  /// Vacantes de empleo (Kevin, solo buscadores de empleo con sesión).
  final RepositorioVacantes vacantes;
  const Navegacion({required this.centros, required this.servicios, required this.entidades,
    required this.admin, required this.vacantes});

  /// Pantalla única: el mapa de centros con el asistente Kevin.
  /// La barra de estado es transparente con iconos oscuros (no hay barra superior).
  Widget inicio() => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
    child: PantallaCentros(repositorioCentros: centros, repositorioServicios: servicios,
      abrirCentro: abrirCentro, abrirServicio: abrirServicio,
      botonCuenta: BotonCuenta(sesion: admin.sesion, alPulsar: admin.abrirCuenta),
      sesion: admin.sesion, repositorioVacantes: vacantes, abrirVacante: abrirVacante),
  );

  /// Abre la ficha de una vacante (protegida: solo buscadores de empleo).
  void abrirVacante(BuildContext context, int id) => abrirPantalla(context, FichaVacante(sesion: admin.sesion,
    repositorio: vacantes, id: id, abrirCentro: abrirCentro, abrirEntidad: abrirEntidad));

  /// Abre una ficha de centro e inyecta sus enlaces a otras fichas.
  void abrirCentro(BuildContext context, int id) => abrirPantalla(context,
    FichaCentro(repositorio: centros, id: id, abrirEntidad: abrirEntidad, abrirServicio: abrirServicio));

  /// Abre una ficha de servicio con los enlaces necesarios.
  void abrirServicio(BuildContext context, int id) => abrirPantalla(context,
    FichaServicio(repositorio: servicios, id: id, abrirCentro: abrirCentro, abrirEntidad: abrirEntidad));

  /// Abre una ficha de entidad con los enlaces necesarios.
  void abrirEntidad(BuildContext context, int id) => abrirPantalla(context,
    FichaEntidad(repositorio: entidades, id: id, abrirCentro: abrirCentro, abrirServicio: abrirServicio));
}
