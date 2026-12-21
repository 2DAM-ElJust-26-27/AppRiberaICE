/// «La meua entitat»: el administrador de entidad solo tiene una, así que se abre
/// directamente su formulario (sin pasar por una lista de un solo elemento).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_entidad.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';

class MiEntidad extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final void Function(BuildContext, int entidad) abrirPrestaciones;
  const MiEntidad({super.key, required this.sesion, required this.repositorio, required this.abrirPrestaciones});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesEntidades,
    construir: (context, usuario) => _Contenido(sesion: sesion, repositorio: repositorio,
      abrirPrestaciones: abrirPrestaciones));
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final void Function(BuildContext, int entidad) abrirPrestaciones;
  const _Contenido({required this.sesion, required this.repositorio, required this.abrirPrestaciones});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  // Para el administrador de entidad, la API devuelve una lista con solo la suya.
  late final Future<List<Entidad>> _entidades = widget.repositorio.obtenerEntidades();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Entidad>>(future: _entidades, builder: (context, snapshot) {
    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
      final entidad = snapshot.data!.first;
      return FormularioEntidad(sesion: widget.sesion, repositorio: widget.repositorio, entidad: entidad,
        abrirPrestaciones: () => widget.abrirPrestaciones(context, entidad.id));
    }
    return Scaffold(appBar: AppBar(title: Text(tr(context, 'miEntidad'))),
      body: cargaDatos(_entidades, (lista) => Center(child: Text(tr(context, 'listaVacia')))));
  });
}
