/// Gestiona con setState el flujo de preguntas, filtros y resultados.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_servicios.dart';
import 'package:connectant_ribera/domain/logic/logica_asistente.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/boton_accesibilidad.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';
import 'package:connectant_ribera/ui/widgets/asistente/resumen_respuestas.dart';
import 'package:connectant_ribera/ui/widgets/asistente/pregunta_asistente.dart';
import 'package:connectant_ribera/ui/widgets/asistente/resultados_asistente.dart';
import 'package:connectant_ribera/ui/widgets/asistente/saludo_asistente.dart';

class PantallaAsistente extends StatefulWidget {
  final RepositorioServicios repositorio;
  final void Function(BuildContext, int) abrirServicio;
  const PantallaAsistente({super.key, required this.repositorio, required this.abrirServicio});
  @override
  State<PantallaAsistente> createState() => _PantallaAsistenteState();
}

class _PantallaAsistenteState extends State<PantallaAsistente> {
  // null significa cualquier opción; se conservan las respuestas al retroceder.
  final List<Referencia?> _respuestas = [null, null, null];
  int _paso = 0;
  bool _verResultados = false;
  bool _verTodas = false;
  late Future<List<Servicio>> _candidatos = _solicitar();

  /// Envía exclusivamente las respuestas de los pasos ya confirmados a la API.
  Future<List<Servicio>> _solicitar() => widget.repositorio.obtenerServicios(
    colectivo: _paso > 0 ? _respuestas[0]?.id : null,
    municipio: _paso > 1 ? _respuestas[1]?.id : null,
    tipo: _paso > 2 ? _respuestas[2]?.id : null,
  );

  /// Cambia el paso y vuelve a solicitar los candidatos al repositorio.
  void _irAlPaso(int paso) {
    setState(() {
      _paso = paso;
      _verResultados = false;
      _verTodas = false;
      _candidatos = _solicitar();
    });
  }

  /// Guarda la respuesta elegida y avanza a la siguiente pregunta.
  void _responder(Referencia? valor) {
    _respuestas[_paso] = valor;
    _irAlPaso(_paso + 1);
  }

  /// Vuelve a la pregunta anterior sin perder su respuesta.
  void _retroceder() => _irAlPaso(_paso - 1);

  /// Borra todas las respuestas y vuelve al primer paso.
  void _reiniciar() {
    _respuestas.fillRange(0, 3, null);
    _irAlPaso(0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(bottom: false, child: Column(children: [
      // Cabecera: título y botón de accesibilidad, en el mismo sitio que en las otras pestañas.
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 16, 0), child: Row(children: [
        Expanded(child: Semantics(header: true, child: Text(tr(context, 'servicios'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary)))),
        const BotonAccesibilidad(),
      ])),
      Expanded(child: cargaDatos(_candidatos, (servicios) {
        final resultados = _verResultados || _paso >= 3;
        return Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
            const SaludoAsistente(),
            ResumenRespuestas(respuestas: _respuestas, paso: _paso),
            const SizedBox(height: 12),
            // Cada componente recibe datos y callbacks, no repositorios.
            if (resultados) ...resultadosAsistente(context, servicios: servicios,
              alAbrir: (id) => widget.abrirServicio(context, id))
            else ...preguntaAsistente(context, paso: _paso, cantidad: servicios.length,
              opciones: contarOpciones(servicios, _paso), marcada: _respuestas[_paso], verTodas: _verTodas,
              alResponder: _responder, alVerTodas: () => setState(() => _verTodas = !_verTodas)),
          ])),
          // Botones fijos abajo, siempre a mano.
          Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: resultados
            ? botonesResultados(context, paso: _paso, alRetroceder: _retroceder,
                alContinuar: () => setState(() => _verResultados = false), alReiniciar: _reiniciar)
            : botonesPregunta(context, paso: _paso, cantidad: servicios.length,
                alRetroceder: _retroceder, alCualquiera: () => _responder(null),
                alVerResultados: () => setState(() => _verResultados = true))),
        ]);
      })),
    ])),
  );
}
