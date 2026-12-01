/// Dibuja cartografía y marcadores; comunica las acciones a la pantalla.
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/centros/aviso_mapa.dart';

class MapaCentros extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final conUbicacion = centros.where((c) => c.tieneUbicacion).toList();
    final sinUbicacion = centros.where((c) => !c.tieneUbicacion).toList();
    return Stack(children: [
      FlutterMap(options: const MapOptions(initialCenter: LatLng(39.15, -0.35), initialZoom: 10),
        children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'cat.ribera.connectant_ribera',
          errorTileCallback: (tile, error, stackTrace) => alFallar()),
          MarkerLayer(markers: [for (final centro in conUbicacion)
            Marker(point: LatLng(centro.latitud!, centro.longitud!), width: 40, height: 40,
              alignment: Alignment.topCenter, child: GestureDetector(
                onTap: () => alSeleccionar(centro),
                child: Icon(Icons.location_on, size: 40, color: Theme.of(context).colorScheme.primary))),
          ]),
          const SimpleAttributionWidget(source: Text('OpenStreetMap')),
        ]),
      if (mapaBaseFalla) Positioned(top: 8, left: 8, right: 8, child: AvisoMapa(alVerLista: alVerLista)),
      // Los centros sin coordenadas tienen una vía alternativa de acceso.
      if (sinUbicacion.isNotEmpty) Positioned(left: 8, bottom: 8, child: ActionChip(
        avatar: const Icon(Icons.location_off),
        label: Text(tr(context, 'sinUbicacion', {'cantidad': sinUbicacion.length})),
        onPressed: () => alVerSinUbicacion(sinUbicacion))),
    ]);
  }
}
