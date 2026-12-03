/// Carga la ficha de entidad y delega su presentación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/fichas/contenido_entidad.dart';

class FichaEntidad extends StatefulWidget {
  final RepositorioEntidades repositorio;
  final int id;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirServicio;
  const FichaEntidad({super.key, required this.repositorio, required this.id, required this.abrirCentro, required this.abrirServicio});
  @override
  State<FichaEntidad> createState() => _FichaEntidadState();
}

class _FichaEntidadState extends State<FichaEntidad> {
  // Solicita la ficha una vez al abrirla, nunca en cada build.
  late final Future<Entidad> _entidad = widget.repositorio.obtenerEntidad(widget.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'entidad')), actions: const [BotonAccesibilidad(), SizedBox(width: 8)]),
    body: cargaDatos(_entidad, (entidad) => ContenidoEntidad(entidad: entidad, abrirCentro: widget.abrirCentro, abrirServicio: widget.abrirServicio)),
  );
}
