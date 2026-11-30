import 'package:flutter/material.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_entitat.dart';

/// Pestanya Entitats: llista de les organitzacions.
class PantallaEntitats extends StatefulWidget {
  final Repositori repositori;

  const PantallaEntitats({super.key, required this.repositori});

  @override
  State<PantallaEntitats> createState() => _PantallaEntitatsState();
}

class _PantallaEntitatsState extends State<PantallaEntitats> {
  late final Future<List<Entitat>> _entitats = widget.repositori.entitats();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entitats')),
      body: ambDades(_entitats, (entitats) {
        return ListView(
          children: [
            for (final e in entitats)
              ListTile(
                leading: const Icon(Icons.apartment),
                title: Text(e.nom),
                subtitle: Text([e.formaJuridica?.nom, e.municipi?.nom].whereType<String>().join(' · ')),
                onTap: () => obri(context, FitxaEntitat(widget.repositori, e.id)),
              ),
          ],
        );
      }),
    );
  }
}
