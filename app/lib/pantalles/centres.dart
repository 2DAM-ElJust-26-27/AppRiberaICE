import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_centre.dart';

/// Pestanya Centres: mapa (o llista) amb un filtre per servei.
class PantallaCentres extends StatefulWidget {
  final Repositori repositori;

  const PantallaCentres({super.key, required this.repositori});

  @override
  State<PantallaCentres> createState() => _PantallaCentresState();
}

class _PantallaCentresState extends State<PantallaCentres> {
  late Future<List<Centre>> _centres = widget.repositori.centres();
  late final Future<List<Servei>> _serveis = widget.repositori.serveis();
  int? _serveiTriat;            // null = tots els serveis
  bool _veureLlista = false;    // false = mapa, true = llista
  bool _mapaBaseFalla = false;  // no s'han pogut descarregar les imatges del mapa

  /// Quan l'usuari tria un servei, el filtre el fa l'API.
  void _triaServei(int? serveiId) {
    setState(() {
      _serveiTriat = serveiId;
      _centres = widget.repositori.centres(servei: serveiId);
    });
  }

  /// Si el mapa base (OpenStreetMap) no carrega, ho avisem una sola vegada.
  /// Els punts, la targeta i les fitxes continuen funcionant, i la llista no depén del mapa.
  void _mapaNoCarrega() {
    if (_mapaBaseFalla) return;
    // L'error arriba mentre Flutter dibuixa: canviem l'estat en acabar el fotograma
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _mapaBaseFalla = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Centres'),
        actions: [
          IconButton(
            tooltip: _veureLlista ? 'Veure el mapa' : 'Veure la llista',
            icon: Icon(_veureLlista ? Icons.map : Icons.list),
            onPressed: () => setState(() => _veureLlista = !_veureLlista),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // Si l'API falla, el missatge d'error ja ix baix: ací no mostrem res
            child: FutureBuilder(
              future: _serveis,
              builder: (context, snapshot) => snapshot.hasData ? _filtre(snapshot.data!) : const SizedBox.shrink(),
            ),
          ),
          Expanded(
            child: ambDades(_centres, (centres) => _veureLlista ? _llista(centres) : _mapa(centres)),
          ),
        ],
      ),
    );
  }

  /// Desplegable amb els serveis que es fan en algun centre.
  Widget _filtre(List<Servei> serveis) {
    return DropdownButton<int?>(
      isExpanded: true,
      value: _serveiTriat,
      items: [
        const DropdownMenuItem(value: null, child: Text('Tots els serveis')),
        for (final s in serveis.where((s) => s.teCentres))
          DropdownMenuItem(value: s.id, child: Text(s.nom, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: _triaServei,
    );
  }

  Widget _mapa(List<Centre> centres) {
    final ambUbicacio = centres.where((c) => c.teUbicacio).toList();
    final senseUbicacio = centres.where((c) => !c.teUbicacio).toList();

    return Stack(
      children: [
        FlutterMap(
          options: const MapOptions(initialCenter: LatLng(39.15, -0.35), initialZoom: 10),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'cat.ribera.connectant_ribera',
              errorTileCallback: (tile, error, stackTrace) => _mapaNoCarrega(),
            ),
            MarkerLayer(
              markers: [
                for (final c in ambUbicacio)
                  Marker(
                    point: LatLng(c.latitud!, c.longitud!),
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => _mostraCentre(c),
                      child: Icon(Icons.location_on, size: 40, color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
              ],
            ),
            const SimpleAttributionWidget(source: Text('OpenStreetMap')),
          ],
        ),
        if (_mapaBaseFalla)
          Positioned(top: 8, left: 8, right: 8, child: _avisMapa()),
        // Els centres sense punt no ixen al mapa, però continuen accessibles des d'ací
        if (senseUbicacio.isNotEmpty)
          Positioned(
            left: 8,
            bottom: 8,
            child: ActionChip(
              avatar: const Icon(Icons.location_off),
              label: Text('${senseUbicacio.length} sense ubicació'),
              onPressed: () => _mostraSenseUbicacio(senseUbicacio),
            ),
          ),
      ],
    );
  }

  Widget _avisMapa() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_off),
        title: const Text('No s\'ha pogut carregar el mapa'),
        subtitle: const Text('Els punts i les fitxes funcionen igual. També pots veure la llista.'),
        trailing: TextButton(
          onPressed: () => setState(() => _veureLlista = true),
          child: const Text('Veure la llista'),
        ),
      ),
    );
  }

  Widget _llista(List<Centre> centres) {
    return ListView(
      children: [
        for (final c in centres)
          ListTile(
            leading: Icon(c.teUbicacio ? Icons.place : Icons.location_off),
            title: Text(c.nom),
            subtitle: Text(c.municipi?.nom ?? ''),
            onTap: () => obri(context, FitxaCentre(widget.repositori, c.id)),
          ),
      ],
    );
  }

  /// En tocar un punt del mapa, ix una targeta des de baix.
  void _mostraCentre(Centre c) {
    showModalBottomSheet(
      context: context,
      builder: (contextFulla) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.nom, style: Theme.of(contextFulla).textTheme.titleLarge),
            if (c.tipus != null) Text(c.tipus!.nom),
            Text([c.adreca, c.municipi?.nom].whereType<String>().join(', ')),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.pop(contextFulla);                          // tanca la targeta
                obri(context, FitxaCentre(widget.repositori, c.id));  // i obri la fitxa
              },
              child: const Text('Veure la fitxa'),
            ),
          ],
        ),
      ),
    );
  }

  /// Llista dels centres que no tenen punt al mapa.
  void _mostraSenseUbicacio(List<Centre> centres) {
    showModalBottomSheet(
      context: context,
      builder: (contextFulla) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text('Centres sense ubicació al mapa')),
          for (final c in centres)
            ListTile(
              leading: const Icon(Icons.location_off),
              title: Text(c.nom),
              subtitle: Text(c.municipi?.nom ?? ''),
              onTap: () {
                Navigator.pop(contextFulla);
                obri(context, FitxaCentre(widget.repositori, c.id));
              },
            ),
        ],
      ),
    );
  }
}
