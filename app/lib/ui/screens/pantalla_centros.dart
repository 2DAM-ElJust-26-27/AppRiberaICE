/// Coordina estado, consultas y acciones de la pantalla de centros.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_contraste.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/centros/chips_tipos_centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/filtro_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/lista_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/mapa_centros.dart';
import 'package:connectant_ribera/ui/widgets/centros/tarjeta_centro.dart';
import 'package:connectant_ribera/ui/widgets/centros/centros_sin_ubicacion.dart';

class PantallaCentros extends StatefulWidget {
  final RepositorioCentros repositorioCentros;
  final RepositorioServicios repositorioServicios;
  final void Function(BuildContext, int) abrirCentro;
  const PantallaCentros({super.key, required this.repositorioCentros,
    required this.repositorioServicios, required this.abrirCentro});
  @override
  State<PantallaCentros> createState() => _PantallaCentrosState();
}

class _PantallaCentrosState extends State<PantallaCentros> {
  // Las consultas se guardan para no repetirlas en cada build.
  late Future<List<Centro>> _centros = widget.repositorioCentros.obtenerCentros();
  late final Future<List<Servicio>> _servicios = widget.repositorioServicios.obtenerServicios();
  // Los tipos de las píldoras salen de todos los centros (sin filtrar), una sola vez.
  late final Future<List<Referencia>> _tipos = widget.repositorioCentros.obtenerCentros().then(_tiposDe);
  int? _servicioSeleccionado;
  int? _tipoSeleccionado;
  bool _verLista = false;
  bool _mapaBaseFalla = false;

  /// Tipos distintos de una lista de centros, ordenados por nombre.
  static List<Referencia> _tiposDe(List<Centro> centros) {
    final tipos = {for (final c in centros) if (c.tipo != null) c.tipo!}.toList();
    tipos.sort((a, b) => a.nombre.compareTo(b.nombre));
    return tipos;
  }

  /// Vuelve a pedir los centros con los dos filtros combinados (los aplica la API).
  void _filtra({required int? servicio, required int? tipo}) {
    setState(() {
      _servicioSeleccionado = servicio;
      _tipoSeleccionado = tipo;
      _centros = widget.repositorioCentros.obtenerCentros(servicio: servicio, tipo: tipo);
    });
  }

  /// Avisa del error de teselas después de terminar el fotograma actual.
  void _mapaNoCarga() {
    if (_mapaBaseFalla) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_mapaBaseFalla) setState(() => _mapaBaseFalla = true);
    });
  }

  /// Delega la apertura de la ficha al componente de navegación.
  void _abrirCentro(int id) => widget.abrirCentro(context, id);

  /// Barra de servicio y píldoras de tipo. Si la API falla, no se muestran:
  /// el error principal ya aparece en el contenido.
  Widget _filtros() => Column(mainAxisSize: MainAxisSize.min, children: [
    Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: FutureBuilder(
      future: _servicios,
      builder: (context, snapshot) => snapshot.hasData
        ? FiltroCentros(servicios: snapshot.data!, seleccionado: _servicioSeleccionado,
            alSeleccionar: (id) => _filtra(servicio: id, tipo: _tipoSeleccionado))
        : const SizedBox.shrink())),
    FutureBuilder(
      future: _tipos,
      builder: (context, snapshot) => snapshot.hasData && snapshot.data!.isNotEmpty
        ? ChipsTiposCentro(tipos: snapshot.data!, seleccionado: _tipoSeleccionado,
            alSeleccionar: (id) => _filtra(servicio: _servicioSeleccionado, tipo: id))
        : const SizedBox.shrink()),
  ]);

  Widget _mapa(List<Centro> centros) => MapaCentros(centros: centros, mapaBaseFalla: _mapaBaseFalla,
    alFallar: _mapaNoCarga, alVerLista: () => setState(() => _verLista = true),
    alSeleccionar: (centro) => mostrarTarjetaCentro(context, centro, _abrirCentro),
    alVerSinUbicacion: (lista) => mostrarCentrosSinUbicacion(context, lista, _abrirCentro));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'centros')), actions: [const BotonContraste(), IconButton(
      tooltip: tr(context, _verLista ? 'verMapa' : 'verLista'),
      icon: Icon(_verLista ? Icons.map : Icons.list),
      onPressed: () => setState(() => _verLista = !_verLista))]),
    // En el mapa, los filtros flotan encima (como en una app de mapas).
    // En la lista, van arriba para no tapar ninguna fila.
    body: _verLista
      ? Column(children: [
          _filtros(),
          Expanded(child: cargaDatos(_centros,
            (centros) => ListaCentros(centros: centros, alAbrir: _abrirCentro))),
        ])
      : Stack(children: [
          Positioned.fill(child: cargaDatos(_centros, _mapa)),
          Positioned(top: 0, left: 0, right: 0, child: _filtros()),
        ]),
  );
}
