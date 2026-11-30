import 'package:flutter/material.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_entitat.dart';
import 'fitxa_servei.dart';

class FitxaCentre extends StatefulWidget {
  final Repositori repositori;
  final int id;

  const FitxaCentre(this.repositori, this.id, {super.key});

  @override
  State<FitxaCentre> createState() => _FitxaCentreState();
}

class _FitxaCentreState extends State<FitxaCentre> {
  // Es demana una sola vegada, en obrir la fitxa (no a cada build)
  late final Future<Centre> _centre = widget.repositori.centre(widget.id);

  @override
  Widget build(BuildContext context) {
    final repo = widget.repositori;
    return Scaffold(
      appBar: AppBar(title: const Text('Centre')),
      body: ambDades(_centre, (centre) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(centre.nom, style: Theme.of(context).textTheme.headlineSmall),
            dada('Tipus', centre.tipus?.nom),
            dada('Adreça', centre.adreca),
            dada('Municipi', centre.municipi?.nom),
            if (centre.titular != null)
              enllac(context, 'Titular: ${centre.titular!.nom}', () => FitxaEntitat(repo, centre.titular!.id)),
            if (centre.gestor != null)
              enllac(context, 'Gestor: ${centre.gestor!.nom}', () => FitxaEntitat(repo, centre.gestor!.id)),
            if (!centre.teUbicacio) const Text('Aquest centre no té ubicació al mapa.'),
            Seccio('Contactes', contactes(centre.contactes)),
            Seccio('Horaris', [for (final h in centre.horaris) Text(h.text)]),
            Seccio('Serveis que s\'hi fan', [
              for (final s in centre.serveis) enllac(context, s.nom, () => FitxaServei(repo, s.id)),
            ]),
          ],
        );
      }),
    );
  }
}
