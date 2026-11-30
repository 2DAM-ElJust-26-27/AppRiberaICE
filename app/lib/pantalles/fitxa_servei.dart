import 'package:flutter/material.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_centre.dart';
import 'fitxa_entitat.dart';

class FitxaServei extends StatefulWidget {
  final Repositori repositori;
  final int id;

  const FitxaServei(this.repositori, this.id, {super.key});

  @override
  State<FitxaServei> createState() => _FitxaServeiState();
}

class _FitxaServeiState extends State<FitxaServei> {
  late final Future<Servei> _servei = widget.repositori.servei(widget.id);

  @override
  Widget build(BuildContext context) {
    final repo = widget.repositori;
    return Scaffold(
      appBar: AppBar(title: const Text('Servei')),
      body: ambDades(_servei, (servei) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(servei.nom, style: Theme.of(context).textTheme.headlineSmall),
            dada('Descripció', servei.descripcio),
            dada('Com s\'hi accedeix', servei.viaAcces),
            dada('Cobertura', servei.cobertura),
            dada('Observacions', servei.observacions),
            Seccio('Per a qui és', [
              Wrap(spacing: 8, children: [for (final c in servei.collectius) Chip(label: Text(c.nom))]),
            ]),
            Seccio('Contactes', contactes(servei.contactes)),
            Seccio('Horaris', [for (final h in servei.horaris) Text(h.text)]),
            // Prestació: qui el fa i on. Si no hi ha centres, la ubicació és desconeguda.
            Seccio('Qui el presta i on', [
              for (final p in servei.prestacions) ...[
                enllac(context, p.entitat.nom, () => FitxaEntitat(repo, p.entitat.id)),
                for (final c in p.centres)
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: enllac(context, c.nom, () => FitxaCentre(repo, c.id)),
                  ),
              ],
            ]),
          ],
        );
      }),
    );
  }
}
