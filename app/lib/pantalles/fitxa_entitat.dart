import 'package:flutter/material.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_centre.dart';
import 'fitxa_servei.dart';

class FitxaEntitat extends StatefulWidget {
  final Repositori repositori;
  final int id;

  const FitxaEntitat(this.repositori, this.id, {super.key});

  @override
  State<FitxaEntitat> createState() => _FitxaEntitatState();
}

class _FitxaEntitatState extends State<FitxaEntitat> {
  late final Future<Entitat> _entitat = widget.repositori.entitat(widget.id);

  @override
  Widget build(BuildContext context) {
    final repo = widget.repositori;
    return Scaffold(
      appBar: AppBar(title: const Text('Entitat')),
      body: ambDades(_entitat, (entitat) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(entitat.nom, style: Theme.of(context).textTheme.headlineSmall),
            dada('Forma jurídica', entitat.formaJuridica?.nom),
            dada('Sector', entitat.sector),
            dada('Adreça', entitat.adreca),
            dada('Municipi', entitat.municipi?.nom),
            Seccio('Contactes', contactes(entitat.contactes)),
            Seccio('Horaris', [for (final h in entitat.horaris) Text(h.text)]),
            Seccio('Serveis que presta', [
              for (final s in entitat.serveis) enllac(context, s.nom, () => FitxaServei(repo, s.id)),
            ]),
            Seccio('Centres', [
              for (final c in entitat.centres) enllac(context, c.nom, () => FitxaCentre(repo, c.id)),
            ]),
          ],
        );
      }),
    );
  }
}
