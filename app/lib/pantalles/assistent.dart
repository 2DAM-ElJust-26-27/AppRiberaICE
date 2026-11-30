import 'package:flutter/material.dart';

import '../dades/repositori.dart';
import '../models.dart';
import '../widgets.dart';
import 'fitxa_servei.dart';

/// Pestanya Serveis: l'assistent «Kevin» fa tres preguntes.
/// Cada resposta es convertix en un filtre que aplica l'API (no l'app).
/// Es pot tornar arrere sense perdre les respostes i veure els resultats en qualsevol moment.
class PantallaAssistent extends StatefulWidget {
  final Repositori repositori;

  const PantallaAssistent({super.key, required this.repositori});

  @override
  State<PantallaAssistent> createState() => _PantallaAssistentState();
}

class _PantallaAssistentState extends State<PantallaAssistent> {
  static const _preguntes = [
    'Per a qui és l\'ajuda?',
    'En quin municipi la necessites?',
    'Quin tipus de lloc prefereixes?',
  ];

  /// Resposta de cada pregunta (null = qualsevol). Es guarden encara que tornem arrere.
  final List<Referencia?> _respostes = [null, null, null];
  int _pas = 0;                   // pregunta actual: 0, 1 o 2. 3 = ja no queden preguntes
  bool _veureResultats = false;   // l'usuari vol veure la llista ja

  late Future<List<Servei>> _candidats = _demana();

  /// Demana a l'API els serveis que complixen les respostes de les preguntes ja passades.
  Future<List<Servei>> _demana() {
    return widget.repositori.serveis(
      collectiu: _pas > 0 ? _respostes[0]?.id : null,
      municipi: _pas > 1 ? _respostes[1]?.id : null,
      tipus: _pas > 2 ? _respostes[2]?.id : null,
    );
  }

  /// Canvia de pas i torna a demanar els serveis.
  void _vesAlPas(int pas) {
    setState(() {
      _pas = pas;
      _veureResultats = false;
      _candidats = _demana();
    });
  }

  void _respon(Referencia? valor) {
    _respostes[_pas] = valor;
    _vesAlPas(_pas + 1);
  }

  /// A la pregunta anterior, amb la resposta que hi havíem donat marcada.
  void _enrere() => _vesAlPas(_pas - 1);

  void _reinicia() {
    _respostes.fillRange(0, 3, null);
    _vesAlPas(0);
  }

  /// Opcions de la pregunta actual a partir dels serveis que queden, i quants n'hi ha de cada.
  Map<Referencia, int> _opcions(List<Servei> serveis) {
    final recomptes = <Referencia, int>{};
    for (final s in serveis) {
      final valors = [s.collectius, s.municipis, s.tipusCentre][_pas];
      for (final v in valors) {
        recomptes[v] = (recomptes[v] ?? 0) + 1;
      }
    }
    return recomptes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Serveis')),
      body: ambDades(_candidats, (serveis) {
        final resultats = _veureResultats || _pas >= 3;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ListTile(
              leading: CircleAvatar(child: Icon(Icons.support_agent)),
              title: Text('Hola, sóc en Kevin'),
              subtitle: Text('Et faré unes preguntes per trobar el servei que necessites.'),
            ),
            _resumRespostes(),
            const SizedBox(height: 8),
            if (resultats) ..._resultats(serveis) else ..._pregunta(serveis),
          ],
        );
      }),
    );
  }

  /// Respostes donades fins ara (només les de les preguntes ja passades).
  Widget _resumRespostes() {
    final donades = [
      for (var i = 0; i < _pas && i < 3; i++)
        if (_respostes[i] != null) _respostes[i]!.nom,
    ];
    if (donades.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, children: [for (final r in donades) Chip(label: Text(r))]);
  }

  List<Widget> _pregunta(List<Servei> serveis) {
    final opcions = _opcions(serveis);
    final marcada = _respostes[_pas];
    return [
      Text(_preguntes[_pas], style: Theme.of(context).textTheme.titleLarge),
      Text('Ara mateix encaixen ${serveis.length} serveis'),
      const SizedBox(height: 8),
      if (opcions.isEmpty) const Text('Cap dels serveis que queden té aquesta dada. Pots continuar.'),
      for (final opcio in opcions.keys)
        Card(
          child: ListTile(
            leading: Icon(opcio == marcada ? Icons.check_circle : Icons.circle_outlined),
            title: Text(opcio.nom),
            trailing: Text('${opcions[opcio]}'),
            onTap: () => _respon(opcio),
          ),
        ),
      TextButton(onPressed: () => _respon(null), child: const Text('Qualsevol')),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          if (_pas > 0) OutlinedButton.icon(onPressed: _enrere, icon: const Icon(Icons.arrow_back), label: const Text('Enrere')),
          FilledButton(
            onPressed: () => setState(() => _veureResultats = true),
            child: Text('Veure els ${serveis.length} serveis ara'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _resultats(List<Servei> serveis) {
    return [
      Text(serveis.isEmpty ? 'Cap servei complix totes les respostes' : 'Et recomane aquests serveis:',
          style: Theme.of(context).textTheme.titleLarge),
      if (serveis.isEmpty) const Text('Torna arrere i canvia alguna resposta, o tria «Qualsevol».'),
      const SizedBox(height: 8),
      for (final s in serveis)
        Card(
          child: ListTile(
            title: Text(s.nom),
            subtitle: Text(s.descripcio ?? ''),
            onTap: () => obri(context, FitxaServei(widget.repositori, s.id)),
          ),
        ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          if (_pas >= 3)
            OutlinedButton.icon(onPressed: _enrere, icon: const Icon(Icons.arrow_back), label: const Text('Enrere')),
          // Encara queden preguntes: es pot continuar filtrant encara que hi haja pocs resultats
          if (_pas < 3)
            FilledButton(onPressed: () => setState(() => _veureResultats = false), child: const Text('Continuar filtrant')),
          TextButton(onPressed: _reinicia, child: const Text('Torna a començar')),
        ],
      ),
    ];
  }
}
