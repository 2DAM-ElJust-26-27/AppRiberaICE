/// Coordina estado, consultas y acciones de la pantalla de centros.
///
/// Mapa: a pantalla completa, con la barra de búsqueda flotando arriba y la píldora
/// «Ver la lista» abajo. Lista: la misma barra arriba y la píldora «Ver el mapa».
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_centros.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/barra_busqueda.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/common/pildora_flotante.dart';
import 'package:connectant_ribera/ui/widgets/common/titulo_lista.dart';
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

  /// Cambia el filtro y solicita al repositorio una nueva lista (lo aplica la API).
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

  void _cambiarVista() => setState(() => _verLista = !_verLista);

  /// Barra de búsqueda con el desplegable de servicios y el botón de accesibilidad.
  /// Mientras carga (o si la API falla) se ve con «Todos los servicios».
  Widget _barra({required bool flotante}) => BarraBusqueda(
    flotante: flotante,
    contenido: FutureBuilder(
      future: _servicios,
      builder: (context, snapshot) => FiltroCentros(servicios: snapshot.data ?? const [],
        seleccionado: _servicioSeleccionado, alSeleccionar: _seleccionarServicio)),
  );

  /// Chip «N centros sin ubicación»: los que no salen en el mapa siguen accesibles.
  Widget _chipSinUbicacion() => FutureBuilder(
    future: _centros,
    builder: (context, snapshot) {
      final sin = (snapshot.data ?? const <Centro>[]).where((c) => !c.tieneUbicacion).toList();
      if (sin.isEmpty) return const SizedBox.shrink();
      return Align(alignment: Alignment.centerLeft, child: ActionChip(
        avatar: const Icon(Icons.location_off_outlined),
        label: Text(tr(context, 'centrosSinUbicacionCorto', {'cantidad': sin.length})),
        backgroundColor: Colors.white, elevation: 3, shadowColor: Colors.black45,
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        onPressed: () => mostrarCentrosSinUbicacion(context, sin, _abrirCentro)));
    });

  Widget _mapa(List<Centro> centros) => MapaCentros(centros: centros, mapaBaseFalla: _mapaBaseFalla,
    alFallar: _mapaNoCarga, alVerLista: () => setState(() => _verLista = true),
    alSeleccionar: (centro) => mostrarTarjetaCentro(context, centro, _abrirCentro));

  @override
  Widget build(BuildContext context) {
    final pildora = PildoraFlotante(
      icono: _verLista ? Icons.map_outlined : Icons.list,
      texto: tr(context, _verLista ? 'verMapa' : 'verLista'),
      alPulsar: _cambiarVista);

    return Scaffold(
      body: Stack(children: [
        if (_verLista)
          // Lista: la barra queda fija arriba y la lista pasa por debajo sin taparla.
          SafeArea(bottom: false, child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: _barra(flotante: false)),
            Expanded(child: cargaDatos(_centros, (centros) => ListaCentros(
              centros: centros, alAbrir: _abrirCentro,
              cabecera: [TituloLista(titulo: tr(context, 'centros'),
                recuento: tr(context, 'numResultados', {'cantidad': centros.length}))]))),
          ]))
        else ...[
          // Mapa a pantalla completa; la cabecera flota encima, como en una app de mapas.
          Positioned.fill(child: cargaDatos(_centros, _mapa)),
          Positioned(top: 0, left: 0, right: 0, child: SafeArea(bottom: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _barra(flotante: true),
              const SizedBox(height: 10),
              _chipSinUbicacion(),
            ])))),
        ],
        Positioned(left: 0, right: 0, bottom: 16, child: Center(child: pildora)),
      ]),
    );
  }
}
