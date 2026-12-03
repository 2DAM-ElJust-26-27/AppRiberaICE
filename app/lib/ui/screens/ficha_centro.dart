/// Carga la ficha de centro y delega su presentación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/fichas/contenido_centro.dart';

class FichaCentro extends StatefulWidget {
  final RepositorioCentros repositorio;
  final int id;
  final void Function(BuildContext, int) abrirEntidad;
  final void Function(BuildContext, int) abrirServicio;
  const FichaCentro({super.key, required this.repositorio, required this.id, required this.abrirEntidad, required this.abrirServicio});
  @override
  State<FichaCentro> createState() => _FichaCentroState();
}

class _FichaCentroState extends State<FichaCentro> {
  // Solicita la ficha una vez al abrirla, nunca en cada build.
  late final Future<Centro> _centro = widget.repositorio.obtenerCentro(widget.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'centro')), actions: const [BotonAccesibilidad(), SizedBox(width: 8)]),
    body: cargaDatos(_centro, (centro) => ContenidoCentro(centro: centro, abrirEntidad: widget.abrirEntidad, abrirServicio: widget.abrirServicio)),
  );
}
