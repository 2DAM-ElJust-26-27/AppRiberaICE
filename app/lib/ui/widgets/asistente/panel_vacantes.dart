/// Kevin para quien busca empleo: primero la zona (municipio) y luego el puesto de trabajo.
/// Las opciones salen de las vacantes abiertas que quedan con las respuestas dadas.
/// Guarda su propio estado (respuestas y paso) mientras el panel está abierto.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_vacantes.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_lista.dart';

class PanelVacantes extends StatefulWidget {
  final RepositorioVacantes repositorio;
  final ValueChanged<int> alAbrirVacante;
  const PanelVacantes({super.key, required this.repositorio, required this.alAbrirVacante});
  @override
  State<PanelVacantes> createState() => _PanelVacantesState();
}

class _PanelVacantesState extends State<PanelVacantes> {
  static const _preguntas = ['preguntaZona', 'preguntaPuesto'];

  // null = «Qualsevol». [0] municipio, [1] puesto de trabajo.
  final List<Referencia?> _respuestas = [null, null];
  int _paso = 0;                // 0, 1; 2 = ya no quedan preguntas
  bool _verResultados = false;
  late Future<List<Vacante>> _vacantes = _pedir();

  Future<List<Vacante>> _pedir() => widget.repositorio.obtenerVacantes(
    municipio: _paso > 0 ? _respuestas[0]?.id : null,
    categoria: _paso > 1 ? _respuestas[1]?.id : null);

  void _irAlPaso(int paso) => setState(() {
    _paso = paso;
    _verResultados = false;
    _vacantes = _pedir();
  });

  void _responder(Referencia? valor) {
    _respuestas[_paso] = valor;
    _irAlPaso(_paso + 1);
  }

  void _reiniciar() {
    _respuestas.fillRange(0, 2, null);
    _irAlPaso(0);
  }

  /// Cuántas vacantes hay de cada municipio o de cada puesto, de más a menos.
  Map<Referencia, int> _opciones(List<Vacante> vacantes) {
    final recuentos = <Referencia, int>{};
    for (final v in vacantes) {
      final clave = _paso == 0 ? v.municipio : v.categoria;
      recuentos[clave] = (recuentos[clave] ?? 0) + 1;
    }
    final ordenadas = recuentos.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in ordenadas) e.key: e.value};
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Vacante>>(future: _vacantes, builder: (context, snapshot) {
    if (snapshot.hasError) return MensajeError(snapshot.error);
    if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
      return const SizedBox(height: 160, child: IndicadorCarga());
    }
    final vacantes = snapshot.data!;
    final resultados = _verResultados || _paso >= 2;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(14, 10, 14, 6), children: [
        if (_resumen.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6),
          child: Text(_resumen, style: const TextStyle(fontWeight: FontWeight.bold))),
        if (resultados) ..._resultados(context, vacantes) else ..._pregunta(context, vacantes),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(14, 2, 14, 10), child: _botones(context, vacantes.length, resultados)),
    ]);
  });

  String get _resumen => [
    for (var i = 0; i < _paso && i < 2; i++)
      if (_respuestas[i] != null) _respuestas[i]!.nombre,
  ].join(' · ');

  List<Widget> _pregunta(BuildContext context, List<Vacante> vacantes) {
    final esquema = Theme.of(context).colorScheme;
    final opciones = _opciones(vacantes);
    return [
      Text('${tr(context, 'pasoPreguntaDe', {'paso': _paso + 1, 'total': 2})} · '
        '${tr(context, 'vacantesAbiertas', {'cantidad': vacantes.length})}',
        style: TextStyle(fontSize: 13, color: esquema.onSurfaceVariant)),
      const SizedBox(height: 2),
      Semantics(header: true, child: Text(tr(context, _preguntas[_paso]),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
      const SizedBox(height: 6),
      if (opciones.isEmpty) Text(tr(context, 'sinVacantes')),
      for (final o in opciones.entries) Card(
        margin: const EdgeInsets.symmetric(vertical: 3),
        child: ListTile(
          dense: true,
          leading: CircleAvatar(radius: 16, backgroundColor: esquema.secondaryContainer,
            child: Icon(_paso == 0 ? Icons.location_city_outlined : Icons.work_outline, size: 18,
              color: esquema.onSecondaryContainer)),
          title: Text(o.key.nombre, style: const TextStyle(fontSize: 15)),
          trailing: Text('${o.value}', style: TextStyle(color: esquema.onSurfaceVariant)),
          selected: _respuestas[_paso] == o.key,
          onTap: () => _responder(o.key),
        )),
    ];
  }

  List<Widget> _resultados(BuildContext context, List<Vacante> vacantes) => [
    Semantics(header: true, child: Text(tr(context, vacantes.isEmpty ? 'sinVacantes' : 'vacantesEncontradas'),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
    const SizedBox(height: 6),
    for (final v in vacantes) TarjetaLista(compacta: true, icono: Icons.work_outline, titulo: v.titulo,
      subtitulo: [v.categoria.nombre, v.municipio.nombre, if (v.entidad != null) v.entidad!.nombre].join(' · '),
      alPulsar: () => widget.alAbrirVacante(v.id)),
  ];

  Widget _botones(BuildContext context, int cantidad, bool resultados) {
    const estilo = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(44, 46)),
      textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.bold)));
    if (resultados) {
      return Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _paso >= 2 ? _irAlPaso(_paso - 1)
            : setState(() => _verResultados = false),
          style: estilo, icon: const Icon(Icons.arrow_back), label: Text(tr(context, 'atras')))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(onPressed: _reiniciar, style: estilo,
          child: Text(tr(context, 'reiniciar'), textAlign: TextAlign.center))),
      ]);
    }
    return Row(children: [
      if (_paso > 0) ...[
        IconButton.outlined(tooltip: tr(context, 'atras'), onPressed: () => _irAlPaso(_paso - 1),
          style: IconButton.styleFrom(fixedSize: const Size(46, 46)), icon: const Icon(Icons.arrow_back)),
        const SizedBox(width: 8),
      ],
      Expanded(flex: 2, child: OutlinedButton(onPressed: () => _responder(null), style: estilo,
        child: Text(tr(context, 'cualquiera')))),
      const SizedBox(width: 8),
      Expanded(flex: 3, child: FilledButton(onPressed: () => setState(() => _verResultados = true), style: estilo,
        child: Text(tr(context, 'verVacantes', {'cantidad': cantidad}), textAlign: TextAlign.center, maxLines: 2))),
    ]);
  }
}
