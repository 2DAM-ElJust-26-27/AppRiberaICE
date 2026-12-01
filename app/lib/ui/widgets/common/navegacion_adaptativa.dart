/// Adapta la disposición de la navegación al ancho disponible.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

class NavegacionAdaptativa extends StatelessWidget {
  final Widget pantalla;
  final int indice;
  final ValueChanged<int> alSeleccionar;
  const NavegacionAdaptativa({super.key, required this.pantalla,
    required this.indice, required this.alSeleccionar});

  @override
  Widget build(BuildContext context) {
    final etiquetas = [tr(context, 'centros'), tr(context, 'servicios'), tr(context, 'entidades')];
    const iconos = [Icons.map, Icons.support_agent, Icons.apartment];
    // Escritorio: barra vertical izquierda; móvil: barra inferior.
    if (MediaQuery.of(context).size.width >= 840) {
      return Scaffold(body: Row(children: [
        NavigationRail(selectedIndex: indice, onDestinationSelected: alSeleccionar,
          labelType: NavigationRailLabelType.all, groupAlignment: 0,
          destinations: [for (var i = 0; i < etiquetas.length; i++)
            NavigationRailDestination(icon: Icon(iconos[i]), label: Text(etiquetas[i]))]),
        const VerticalDivider(width: 1),
        Expanded(child: pantalla),
      ]));
    }
    return Scaffold(body: pantalla, bottomNavigationBar: NavigationBar(
      selectedIndex: indice, onDestinationSelected: alSeleccionar,
      destinations: [for (var i = 0; i < etiquetas.length; i++)
        NavigationDestination(icon: Icon(iconos[i]), label: etiquetas[i])],
    ));
  }
}