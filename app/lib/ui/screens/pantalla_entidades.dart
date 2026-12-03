/// Coordina la carga del listado de entidades y la búsqueda por nombre.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_entidades.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/barra_busqueda.dart';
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
  // Solicita las entidades una sola vez; la búsqueda filtra la lista ya cargada.
  late final Future<List<Entidad>> _entidades = widget.repositorio.obtenerEntidades();
  String _busqueda = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(bottom: false, child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: BarraBusqueda(
        contenido: TextField(
          onChanged: (texto) => setState(() => _busqueda = texto.trim().toLowerCase()),
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 17),
          decoration: InputDecoration(
            hintText: tr(context, 'buscarEntidad'),
            border: InputBorder.none, isCollapsed: true,
          ),
        ),
      )),
      Expanded(child: cargaDatos(_entidades, (entidades) => ListaEntidades(
        entidades: [for (final e in entidades) if (e.nombre.toLowerCase().contains(_busqueda)) e],
        total: entidades.length,
        alAbrir: (id) => widget.abrirEntidad(context, id)))),
    ])),
  );
}
