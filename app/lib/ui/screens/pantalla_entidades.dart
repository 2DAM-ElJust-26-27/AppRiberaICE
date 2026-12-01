/// Coordina la carga del listado de entidades.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_contraste.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/entidades/lista_entidades.dart';

class PantallaEntidades extends StatefulWidget {
  final RepositorioEntidades repositorio;
  final void Function(BuildContext, int) abrirEntidad;
  const PantallaEntidades({super.key, required this.repositorio, required this.abrirEntidad});
  @override
  State<PantallaEntidades> createState() => _PantallaEntidadesState();
}

class _PantallaEntidadesState extends State<PantallaEntidades> {
  // Solicita las entidades una sola vez.
  late final Future<List<Entidad>> _entidades = widget.repositorio.obtenerEntidades();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'entidades')), actions: const [BotonContraste()]),
    body: cargaDatos(_entidades, (entidades) => ListaEntidades(entidades: entidades,
      alAbrir: (id) => widget.abrirEntidad(context, id))),
  );
}