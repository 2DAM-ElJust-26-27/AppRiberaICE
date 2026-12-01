/// Centraliza la creación de pantallas y sus rutas; evita importaciones circulares.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/pantalla_inicio.dart';
import 'package:connectant_ribera/ui/screens/pantalla_centros.dart';
import 'package:connectant_ribera/ui/screens/pantalla_asistente.dart';
import 'package:connectant_ribera/ui/screens/pantalla_entidades.dart';
import 'package:connectant_ribera/ui/screens/ficha_centro.dart';
import 'package:connectant_ribera/ui/screens/ficha_entidad.dart';
import 'package:connectant_ribera/ui/screens/ficha_servicio.dart';

class Navegacion {
  final RepositorioCentros centros;
  final RepositorioServicios servicios;
  final RepositorioEntidades entidades;
  const Navegacion({required this.centros, required this.servicios, required this.entidades});

  /// Construye las pestañas con sus contratos y callbacks específicos.
  Widget inicio() => PantallaInicio(pantallas: [
    PantallaCentros(repositorioCentros: centros, repositorioServicios: servicios, abrirCentro: abrirCentro),
    PantallaAsistente(repositorio: servicios, abrirServicio: abrirServicio),
    PantallaEntidades(repositorio: entidades, abrirEntidad: abrirEntidad),
  ]);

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
