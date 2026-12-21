/// Ficha de una vacante: qué es, dónde, quién la ofrece y cómo apuntarse (Trucar / Correu).
/// Solo para buscadores de empleo con sesión.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/common/acciones_ficha.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/common/dato.dart';
import 'package:connectant_ribera/ui/widgets/common/enlace.dart';
import 'package:connectant_ribera/ui/widgets/common/seccion.dart';
import 'package:connectant_ribera/ui/widgets/fichas/cabecera_ficha.dart';

class FichaVacante extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioVacantes repositorio;
  final int id;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirEntidad;
  const FichaVacante({super.key, required this.sesion, required this.repositorio, required this.id,
    required this.abrirCentro, required this.abrirEntidad});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesBuscarVacantes,
    construir: (context, usuario) => _Contenido(repositorio: repositorio, id: id,
      abrirCentro: abrirCentro, abrirEntidad: abrirEntidad));
}

class _Contenido extends StatefulWidget {
  final RepositorioVacantes repositorio;
  final int id;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirEntidad;
  const _Contenido({required this.repositorio, required this.id, required this.abrirCentro,
    required this.abrirEntidad});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late final Future<Vacante> _vacante = widget.repositorio.obtenerVacante(widget.id);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'vacante'))),
    body: cargaDatos(_vacante, (v) => ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
      CabeceraFicha(nombre: v.titulo, etiqueta: v.categoria.nombre, direccion: v.municipio.nombre),
      AccionesFicha(contactos: v.contactos),
      Seccion(tr(context, 'detalleVacante'), [
        if (v.descripcion != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(v.descripcion!)),
        dato(tr(context, 'plazas'), v.plazas),
        dato(tr(context, 'fechaLimite'), v.fechaLimite),
        dato(tr(context, 'contactoVacante'), v.contacto),
      ]),
      Seccion(tr(context, 'quienOfrece'), [
        if (v.entidad == null) Padding(padding: const EdgeInsets.only(top: 6),
          child: Text(tr(context, 'ofreceAyuntamiento', {'municipio': v.municipio.nombre}))),
        if (v.entidad != null) enlace(v.entidad!.nombre, () => widget.abrirEntidad(context, v.entidad!.id)),
        if (v.centro != null) enlace('${tr(context, 'centro')}: ${v.centro!.nombre}',
          () => widget.abrirCentro(context, v.centro!.id)),
      ]),
    ])),
  );
}
