/// Dibuja cartografía y marcadores; comunica las acciones a la pantalla.
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/centros/atribucion_mapa.dart';
import 'package:connectant_ribera/ui/widgets/centros/aviso_mapa.dart';

class MapaCentros extends StatefulWidget {
  final List<Centro> centros;
  final bool mapaBaseFalla;
  final VoidCallback alFallar;
  final VoidCallback alVerLista;
  final ValueChanged<Centro> alSeleccionar;
  final ValueChanged<List<Centro>> alVerSinUbicacion;
  const MapaCentros({super.key, required this.centros, required this.mapaBaseFalla,
    required this.alFallar, required this.alVerLista, required this.alSeleccionar,
    required this.alVerSinUbicacion});

  @override
  State<MapaCentros> createState() => _MapaCentrosState();
}

class _MapaCentrosState extends State<MapaCentros> {
  // El controlador permite mover el zoom desde los botones.
  final MapController _controlador = MapController();

  /// Acerca el mapa un nivel manteniendo el centro actual.
  void _acercar() => _controlador.move(_controlador.camera.center, _controlador.camera.zoom + 1);

  /// Aleja el mapa un nivel manteniendo el centro actual.
  void _alejar() => _controlador.move(_controlador.camera.center, _controlador.camera.zoom - 1);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conUbicacion = widget.centros.where((c) => c.tieneUbicacion).toList();
    final sinUbicacion = widget.centros.where((c) => !c.tieneUbicacion).toList();
    final esquema = Theme.of(context).colorScheme;
    return Stack(children: [
      FlutterMap(mapController: _controlador,
        options: const MapOptions(initialCenter: LatLng(39.15, -0.35), initialZoom: 10,
          minZoom: 5, maxZoom: 18),
        children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'cat.ribera.connectant_ribera',
          errorTileCallback: (tile, error, stackTrace) => widget.alFallar()),
          MarkerLayer(markers: [for (final centro in conUbicacion)
            Marker(point: LatLng(centro.latitud!, centro.longitud!), width: 40, height: 40,
              alignment: Alignment.topCenter, child: GestureDetector(
                onTap: () => widget.alSeleccionar(centro),
                child: Icon(Icons.location_on, size: 40, color: esquema.primary))),
          ]),
        ]),
      // Abajo, para no quedar tapado por los filtros que flotan arriba.
      if (widget.mapaBaseFalla) Positioned(left: 8, right: 72, bottom: 64,
        child: AvisoMapa(alVerLista: widget.alVerLista)),
      // Los centros sin coordenadas tienen una vía alternativa de acceso.
      if (sinUbicacion.isNotEmpty) Positioned(left: 8, bottom: 8, child: ActionChip(
        avatar: const Icon(Icons.location_off),
        label: Text(tr(context, 'sinUbicacion', {'cantidad': sinUbicacion.length})),
        onPressed: () => widget.alVerSinUbicacion(sinUbicacion))),
      // Crédito de OpenStreetMap, abajo a la derecha.
      const Positioned(right: 8, bottom: 8, child: AtribucionMapa()),
      // Botones de zoom abajo a la derecha, por encima del crédito del mapa.
      Positioned(right: 12, bottom: 44, child: Column(mainAxisSize: MainAxisSize.min, children: [
        FloatingActionButton.small(heroTag: null, tooltip: 'Acercar',
          backgroundColor: esquema.surface, foregroundColor: esquema.primary,
          onPressed: _acercar, child: const Icon(Icons.add)),
        const SizedBox(height: 8),
        FloatingActionButton.small(heroTag: null, tooltip: 'Alejar',
          backgroundColor: esquema.surface, foregroundColor: esquema.primary,
          onPressed: _alejar, child: const Icon(Icons.remove)),
      ])),
    ]);
  }
}