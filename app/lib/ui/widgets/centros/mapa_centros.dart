/// Dibuja cartografía y marcadores; comunica las acciones a la pantalla.
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:connectant_ribera/config/configuracion_letra.dart';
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
  /// Alto que tapa la barra de Kevin cuando está abajo: los botones y el crédito van por encima.
  final double huecoAbajo;
  const MapaCentros({super.key, required this.centros, required this.mapaBaseFalla,
    required this.alFallar, required this.alVerLista, required this.alSeleccionar,
    this.huecoAbajo = 0});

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
    final esquema = Theme.of(context).colorScheme;
    // Margen de la barra de gestos del móvil, si la hay, y de la barra de Kevin.
    final abajo = MediaQuery.paddingOf(context).bottom + widget.huecoAbajo;
    return Stack(children: [
      FlutterMap(mapController: _controlador,
        options: const MapOptions(initialCenter: LatLng(39.15, -0.35), initialZoom: 10,
          minZoom: 5, maxZoom: 18),
        children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'cat.ribera.connectant_ribera',
          errorTileCallback: (tile, error, stackTrace) => widget.alFallar()),
          MarkerLayer(markers: [for (final centro in conUbicacion)
            Marker(point: LatLng(centro.latitud!, centro.longitud!), width: 48, height: 48,
              alignment: Alignment.topCenter, child: Semantics(button: true, label: centro.nombre,
                child: GestureDetector(onTap: () => widget.alSeleccionar(centro),
                  child: Icon(Icons.location_on, size: 44, color: esquema.primary,
                    shadows: const [Shadow(color: Colors.white, blurRadius: 4)])))),
          ]),
        ]),
      // Abajo, para no quedar tapado por los filtros que flotan arriba.
      if (widget.mapaBaseFalla) Positioned(left: 8, right: 72, bottom: (letraAmpliada(context) ? 116 : 84) + abajo,
        child: AvisoMapa(alVerLista: widget.alVerLista)),
      // Crédito de OpenStreetMap, abajo a la derecha.
      Positioned(right: 8, bottom: 8 + abajo, child: const AtribucionMapa()),
      // Botones de zoom abajo a la derecha, por encima del crédito del mapa.
      Positioned(right: 12, bottom: 44 + abajo, child: Column(mainAxisSize: MainAxisSize.min, children: [
        _BotonZoom(icono: Icons.add, texto: tr(context, 'acercar'), alPulsar: _acercar),
        const SizedBox(height: 8),
        _BotonZoom(icono: Icons.remove, texto: tr(context, 'alejar'), alPulsar: _alejar),
      ])),
    ]);
  }
}

/// Botón redondo blanco de 48 con sombra (zoom del mapa).
class _BotonZoom extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;
  const _BotonZoom({required this.icono, required this.texto, required this.alPulsar});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white, shape: const CircleBorder(), elevation: 3, shadowColor: Colors.black45,
    child: IconButton(tooltip: texto, onPressed: alPulsar, iconSize: 26,
      style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
      icon: Icon(icono, color: Theme.of(context).colorScheme.primary)),
  );
}
