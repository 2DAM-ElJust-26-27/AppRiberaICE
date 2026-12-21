/// Crea las pantallas de cuenta y administración e inyecta sus dependencias.
/// Cada pantalla de administración se protege a sí misma por rol (PantallaProtegida).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_centros.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_entidades.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_prestaciones.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_servicios.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_usuarios.dart';
import 'package:connectant_ribera/ui/screens/admin/admin_vacantes.dart';
import 'package:connectant_ribera/ui/screens/admin/mi_entidad.dart';
import 'package:connectant_ribera/ui/screens/admin/panel_admin.dart';
import 'package:connectant_ribera/ui/screens/cuenta/pantalla_cuenta.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';

class NavegacionAdmin {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const NavegacionAdmin({required this.sesion, required this.repositorio});

  void abrirCuenta(BuildContext context) =>
    abrirPantalla(context, PantallaCuenta(sesion: sesion, abrirPanel: abrirPanel));

  void abrirPanel(BuildContext context) => abrirPantalla(context, PanelAdmin(sesion: sesion,
    abrirCentros: abrirCentros, abrirEntidades: abrirEntidades, abrirServicios: abrirServicios,
    abrirUsuarios: abrirUsuarios, abrirPrestaciones: abrirPrestaciones,
    abrirMiEntidad: abrirMiEntidad, abrirVacantes: abrirVacantes));

  void abrirMiEntidad(BuildContext context) => abrirPantalla(context,
    MiEntidad(sesion: sesion, repositorio: repositorio, abrirPrestaciones: abrirPrestaciones));

  void abrirVacantes(BuildContext context) =>
    abrirPantalla(context, AdminVacantes(sesion: sesion, repositorio: repositorio));

  void abrirCentros(BuildContext context) =>
    abrirPantalla(context, AdminCentros(sesion: sesion, repositorio: repositorio));

  void abrirEntidades(BuildContext context) => abrirPantalla(context,
    AdminEntidades(sesion: sesion, repositorio: repositorio, abrirPrestaciones: abrirPrestaciones));

  void abrirServicios(BuildContext context) =>
    abrirPantalla(context, AdminServicios(sesion: sesion, repositorio: repositorio));

  void abrirUsuarios(BuildContext context) =>
    abrirPantalla(context, AdminUsuarios(sesion: sesion, repositorio: repositorio));

  void abrirPrestaciones(BuildContext context, int entidad) =>
    abrirPantalla(context, AdminPrestaciones(sesion: sesion, repositorio: repositorio, entidad: entidad));
}
