/// Coordina estado, consultas y acciones de la pantalla de centros.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_contraste.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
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
  int? _servicioSeleccionado;
  bool _verLista = false;
  bool _mapaBaseFalla = false;

  /// Cambia el filtro y solicita al repositorio una nueva lista.
  void _seleccionarServicio(int? id) {
    setState(() {
      _servicioSeleccionado = id;
      _centros = widget.repositorioCentros.obtenerCentros(servicio: id);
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'centros')), actions: [const BotonContraste(), IconButton(
      tooltip: tr(context, _verLista ? 'verMapa' : 'verLista'),
      icon: Icon(_verLista ? Icons.map : Icons.list),
      onPressed: () => setState(() => _verLista = !_verLista))]),
    body: Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: FutureBuilder(
        future: _servicios,
        // El error principal ya se representa abajo.
        builder: (context, snapshot) => snapshot.hasData
          ? FiltroCentros(servicios: snapshot.data!, seleccionado: _servicioSeleccionado,
              alSeleccionar: _seleccionarServicio) : const SizedBox.shrink())),
      Expanded(child: cargaDatos(_centros, (centros) => _verLista
        ? ListaCentros(centros: centros, alAbrir: _abrirCentro)
        : MapaCentros(centros: centros, mapaBaseFalla: _mapaBaseFalla,
          alFallar: _mapaNoCarga, alVerLista: () => setState(() => _verLista = true),
          alSeleccionar: (centro) => mostrarTarjetaCentro(context, centro, _abrirCentro),
          alVerSinUbicacion: (lista) => mostrarCentrosSinUbicacion(context, lista, _abrirCentro)))),
    ]),
  );
}