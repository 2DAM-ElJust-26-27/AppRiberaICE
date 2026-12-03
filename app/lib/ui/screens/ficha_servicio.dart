/// Carga la ficha de servicio y delega su presentación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/fichas/contenido_servicio.dart';

class FichaServicio extends StatefulWidget {
  final RepositorioServicios repositorio;
  final int id;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirEntidad;
  const FichaServicio({super.key, required this.repositorio, required this.id, required this.abrirCentro, required this.abrirEntidad});
  @override
  State<FichaServicio> createState() => _FichaServicioState();
}

class _FichaServicioState extends State<FichaServicio> {
  // Solicita la ficha una vez al abrirla, nunca en cada build.
  late final Future<Servicio> _servicio = widget.repositorio.obtenerServicio(widget.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'servicio')), actions: const [BotonAccesibilidad(), SizedBox(width: 8)]),
    body: cargaDatos(_servicio, (servicio) => ContenidoServicio(servicio: servicio, abrirCentro: widget.abrirCentro, abrirEntidad: widget.abrirEntidad)),
  );
}
