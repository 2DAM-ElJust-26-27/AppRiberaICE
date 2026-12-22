/// Preguntas de Kevin. Van dentro de la barra de arriba cuando se despliega,
/// encima del mapa, que sigue mostrando solo los centros que encajan con las respuestas.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/logic/logica_asistente.dart';
import 'package:connectant_ribera/ui/widgets/asistente/barra_kevin.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';
import 'package:connectant_ribera/ui/widgets/asistente/pregunta_asistente.dart';
import 'package:connectant_ribera/ui/widgets/asistente/resultados_asistente.dart';
import 'package:connectant_ribera/ui/widgets/asistente/resumen_respuestas.dart';
import 'package:connectant_ribera/ui/widgets/asistente/saludo_asistente.dart';

/// No guarda estado: lo tiene la pantalla, que también filtra el mapa con las mismas respuestas.
class PanelKevin extends StatelessWidget {
  final Future<List<Servicio>> candidatos;
  final List<Referencia?> respuestas;
  final int paso;
  final bool verResultados;
  final bool verTodas;
  final ValueChanged<Referencia?> alResponder;
  final VoidCallback alRetroceder;
  final VoidCallback alVerTodas;
  final VoidCallback alVerResultados;
  final VoidCallback alContinuar;
  final VoidCallback alReiniciar;
  final ValueChanged<int> alAbrirServicio;

  const PanelKevin({super.key, required this.candidatos, required this.respuestas, required this.paso,
    required this.verResultados, required this.verTodas, required this.alResponder,
    required this.alRetroceder, required this.alVerTodas, required this.alVerResultados,
    required this.alContinuar, required this.alReiniciar, required this.alAbrirServicio});

  @override
  Widget build(BuildContext context) {
    // Barra + preguntas: como máximo el 85 % de la pantalla. Lo que no cabe se desplaza.
    final altoMaximo = MediaQuery.sizeOf(context).height * 0.85 - BarraKevin.alto(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: altoMaximo),
      child: FutureBuilder<List<Servicio>>(
        future: candidatos,
        builder: (context, snapshot) {
          if (snapshot.hasError) return MensajeError(snapshot.error);
          // Mientras llegan los servicios de la respuesta nueva, no se enseñan los anteriores.
          if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
            return const SizedBox(height: 160, child: IndicadorCarga());
          }
          return _contenido(context, snapshot.data!);
        },
      ),
    );
  }

  /// Preguntas o resultados, con los botones fijos abajo.
  Widget _contenido(BuildContext context, List<Servicio> servicios) {
    final resultados = verResultados || paso >= 3;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(14, 10, 14, 6), children: [
        if (paso == 0 && !resultados) ...[const SaludoAsistente(), const SizedBox(height: 8)],
        ResumenRespuestas(respuestas: respuestas, paso: paso),
        if (resultados) ...resultadosAsistente(context, servicios: servicios, alAbrir: alAbrirServicio)
        else ...preguntaAsistente(context, paso: paso, cantidad: servicios.length,
          opciones: contarOpciones(servicios, paso), marcada: respuestas[paso], verTodas: verTodas,
          alResponder: alResponder, alVerTodas: alVerTodas),
      ])),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
        child: resultados
          ? botonesResultados(context, paso: paso, alRetroceder: alRetroceder,
              alContinuar: alContinuar, alReiniciar: alReiniciar)
          : botonesPregunta(context, paso: paso, cantidad: servicios.length,
              alRetroceder: alRetroceder, alCualquiera: () => alResponder(null),
              alVerResultados: alVerResultados),
      ),
    ]);
  }
}
