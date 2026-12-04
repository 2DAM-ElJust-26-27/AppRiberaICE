/// Muestra los servicios recomendados y los botones fijos de abajo.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/tarjeta_lista.dart';

/// Botones algo más bajos y con letra más pequeña (siguen midiendo más de 44).
final ButtonStyle _compacto = ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(44, 46)),
  textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
);

/// Presenta los candidatos y comunica la selección.
List<Widget> resultadosAsistente(BuildContext context, {
  required List<Servicio> servicios, required ValueChanged<int> alAbrir,
}) => [
  Semantics(header: true, child: Text(tr(context, servicios.isEmpty ? 'sinResultados' : 'recomendaciones'),
    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
  if (servicios.isEmpty) Padding(padding: const EdgeInsets.only(top: 4),
    child: Text(tr(context, 'consejoSinResultados'))),
  const SizedBox(height: 6),
  for (final servicio in servicios) TarjetaLista(compacta: true, icono: Icons.volunteer_activism_outlined,
    titulo: servicio.nombre, subtitulo: servicio.descripcion, alPulsar: () => alAbrir(servicio.id)),
];

/// Botones fijos: Atrás (al final) o Continuar filtrando (si quedan preguntas) y Volver a empezar.
Widget botonesResultados(BuildContext context, {required int paso,
  required VoidCallback alRetroceder, required VoidCallback alContinuar, required VoidCallback alReiniciar}) {
  return Row(children: [
    if (paso >= 3) Expanded(child: OutlinedButton.icon(onPressed: alRetroceder, style: _compacto,
      icon: const Icon(Icons.arrow_back), label: Text(tr(context, 'atras'))))
    else Expanded(child: FilledButton(onPressed: alContinuar, style: _compacto, child: Text(tr(context, 'continuarFiltrando')))),
    const SizedBox(width: 8),
    Expanded(child: OutlinedButton(onPressed: alReiniciar, style: _compacto, child: Text(tr(context, 'reiniciar'),
      textAlign: TextAlign.center))),
  ]);
}
